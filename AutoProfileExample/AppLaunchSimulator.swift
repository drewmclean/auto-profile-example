import Foundation
import os
import Observation

/// Simulates a realistic iOS app launch with nested and overlapping signpost intervals
/// across multiple subsystems. Designed to generate a rich .trace file for tooling tests.
@MainActor
@Observable
final class AppLaunchSimulator {
    /// Active signpost timing profile. Change this and commit to create a new performance state.
    static var profile: SignpostProfile = .baseline

    /// Speed multiplier — orthogonal to profile. Controls absolute scale of all timings.
    static var speed: SimulationSpeed = .normal

    var phase: String = "Idle"
    var isRunning = false

    func runFullLaunchSimulation() async {
        guard !isRunning else { return }
        isRunning = true

        // Resolve profile once per run — picks random base from each range
        let p = ResolvedProfile(from: Self.profile, speed: Self.speed)

        // Top-level launch interval wrapping everything
        let launchSignposter = Signposters.appLaunch
        let launchID = launchSignposter.makeSignpostID()
        let launchState = launchSignposter.beginInterval("App Launch", id: launchID, "cold-start")

        Signposters.poi.emitEvent("Launch Begin")

        // Phase 1: Pre-main / early init
        phase = "Early Init"
        await simulateEarlyInit(p)

        // Phase 2: Auth
        phase = "Authentication"
        await simulateAuth(p)

        // Phase 3: Data layer
        phase = "Data Layer"
        await simulateDataLayer(p)

        // Phase 4: First screen render (networking + rendering overlap)
        phase = "First Screen"
        await simulateFirstScreenLoad(p)

        // Phase 5: Post-launch background work
        phase = "Background Work"
        await simulateBackgroundWork(p)

        Signposters.poi.emitEvent("Launch Complete")
        launchSignposter.endInterval("App Launch", launchState, "cold-start")

        phase = "Done"
        isRunning = false
    }

    // MARK: - Phase Simulators

    private func simulateEarlyInit(_ p: ResolvedProfile) async {
        await signpostedInterval(Signposters.appLaunch, name: "Early Init", duration: p.jittered(p.earlyInit))

        // Nested: config loading
        await signpostedInterval(Signposters.appLaunch, name: "Load Config", message: "UserDefaults + plist", duration: p.jittered(p.loadConfig))

        // Nested: feature flags
        await signpostedInterval(Signposters.appLaunch, name: "Feature Flags", message: "remote config", duration: p.jittered(p.featureFlags))
    }

    private func simulateAuth(_ p: ResolvedProfile) async {
        let authSignposter = Signposters.login
        let authID = authSignposter.makeSignpostID()
        let authState = authSignposter.beginInterval("Login Flow", id: authID, "biometric + token")

        // Token refresh (nested inside login)
        await signpostedInterval(Signposters.tokenRefresh, name: "Token Refresh", message: "keychain lookup", duration: p.jittered(p.tokenRefresh))

        // Network call to validate token
        await signpostedInterval(Signposters.httpRequest, name: "HTTP Request", message: "POST /api/v1/auth/validate", duration: p.jittered(p.authValidate))

        await signpostedInterval(Signposters.httpResponse, name: "HTTP Response", message: "200 OK /api/v1/auth/validate", duration: p.jittered(p.feedResponse))

        // Biometric check
        await signpostedInterval(Signposters.login, name: "Biometric Verify", message: "FaceID", duration: p.jittered(p.biometric))

        authSignposter.endInterval("Login Flow", authState, "biometric + token")
    }

    private func simulateDataLayer(_ p: ResolvedProfile) async {
        // DB migration check
        await signpostedInterval(Signposters.migration, name: "Migration Check", message: "v3 -> v4", duration: p.jittered(p.migrationCheck))

        // Core Data stack init
        let cdSignposter = Signposters.coreData
        let cdID = cdSignposter.makeSignpostID()
        let cdState = cdSignposter.beginInterval("CoreData Stack Init", id: cdID, "persistent container")

        await signpostedInterval(Signposters.coreData, name: "Load Persistent Store", message: "SQLite WAL", duration: p.jittered(p.persistentStore))
        await signpostedInterval(Signposters.coreData, name: "Warm Object Cache", message: "500 objects", duration: p.jittered(p.cacheWarm))

        cdSignposter.endInterval("CoreData Stack Init", cdState, "persistent container")

        // Fetch initial data from API
        await signpostedInterval(Signposters.httpRequest, name: "HTTP Request", message: "GET /api/v1/feed?page=1", duration: p.jittered(p.feedFetch))
        await signpostedInterval(Signposters.httpResponse, name: "HTTP Response", message: "200 OK /api/v1/feed (42 items)", duration: p.jittered(p.feedResponse))

        // Parse and insert
        await signpostedInterval(Signposters.coreData, name: "Batch Insert", message: "42 FeedItem entities", duration: p.jittered(p.batchInsert))
    }

    private func simulateFirstScreenLoad(_ p: ResolvedProfile) async {
        let layoutSignposter = Signposters.viewLayout
        let layoutID = layoutSignposter.makeSignpostID()
        let layoutState = layoutSignposter.beginInterval("First Screen Layout", id: layoutID, "FeedViewController")

        // Overlapping: image loading happens concurrently with layout
        async let imageWork: () = simulateImagePipeline(p)

        // Layout passes
        await signpostedInterval(Signposters.viewLayout, name: "Calculate Layout", message: "collection view", duration: p.jittered(p.calculateLayout))
        await signpostedInterval(Signposters.viewLayout, name: "Apply Layout", message: "42 cells", duration: p.jittered(p.applyLayout))

        // Draw pass
        await signpostedInterval(Signposters.viewDraw, name: "Draw Cells", message: "visible: 8 cells", duration: p.jittered(p.drawCells))

        // Wait for concurrent image work
        await imageWork

        layoutSignposter.endInterval("First Screen Layout", layoutState, "FeedViewController")

        Signposters.poi.emitEvent("First Frame Rendered")
    }

    private func simulateImagePipeline(_ p: ResolvedProfile) async {
        // Simulate decoding + resizing several images concurrently
        await withTaskGroup(of: Void.self) { group in
            for i in 1...5 {
                group.addTask {
                    await signpostedInterval(
                        Signposters.imageDecode,
                        name: "Image Decode",
                        message: "feed_image_\(i).jpg",
                        duration: p.jittered(p.imageDecode)
                    )
                    await signpostedInterval(
                        Signposters.imageResize,
                        name: "Image Resize",
                        message: "feed_image_\(i).jpg 1200x800 -> 375x250",
                        duration: p.jittered(p.imageResize)
                    )
                }
            }
        }
    }

    private func simulateBackgroundWork(_ p: ResolvedProfile) async {
        // Several background tasks that happen after first frame
        await withTaskGroup(of: Void.self) { group in
            // Prefetch next page
            group.addTask {
                await signpostedInterval(
                    Signposters.httpRequest,
                    name: "HTTP Request",
                    message: "GET /api/v1/feed?page=2 (prefetch)",
                    duration: p.jittered(p.prefetchRequest)
                )
                await signpostedInterval(
                    Signposters.httpResponse,
                    name: "HTTP Response",
                    message: "200 OK /api/v1/feed?page=2",
                    duration: p.jittered(p.feedResponse)
                )
                await signpostedInterval(
                    Signposters.coreData,
                    name: "Batch Insert",
                    message: "38 FeedItem entities (page 2)",
                    duration: p.jittered(p.batchInsert)
                )
            }

            // Analytics flush (HTTP + sync processing)
            group.addTask {
                await signpostedInterval(
                    Signposters.httpRequest,
                    name: "HTTP Request",
                    message: "POST /api/v1/analytics/batch",
                    duration: p.jittered(p.analyticsFlush)
                )
                await signpostedInterval(
                    Signposters.analyticsSync,
                    name: "Analytics Sync",
                    message: "batch upload + local purge",
                    duration: p.jittered(p.analyticsSync)
                )
            }

            // Image cache warm-up
            group.addTask {
                for i in 6...10 {
                    await signpostedInterval(
                        Signposters.imageDecode,
                        name: "Image Decode",
                        message: "feed_image_\(i).jpg (prefetch)",
                        duration: p.jittered(p.imageDecode)
                    )
                }
            }

            // Push notification registration
            group.addTask {
                await signpostedInterval(
                    Signposters.httpRequest,
                    name: "HTTP Request",
                    message: "PUT /api/v1/devices/push-token",
                    duration: p.jittered(p.pushRegistration)
                )
            }
        }
    }
}
