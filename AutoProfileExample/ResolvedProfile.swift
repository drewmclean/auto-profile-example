import Foundation

/// A profile with all ranges resolved to single base values for one simulation run.
/// Created at the start of each run — picks a random base from each range,
/// multiplied by the speed factor. Individual calls add ±10% jitter.
struct ResolvedProfile {
    // Resolved base values (milliseconds)
    let earlyInit: Int
    let loadConfig: Int
    let featureFlags: Int
    let tokenRefresh: Int
    let authValidate: Int
    let biometric: Int
    let migrationCheck: Int
    let persistentStore: Int
    let cacheWarm: Int
    let feedFetch: Int
    let feedResponse: Int
    let batchInsert: Int
    let calculateLayout: Int
    let applyLayout: Int
    let drawCells: Int
    let imageDecode: Int
    let imageResize: Int
    let prefetchRequest: Int
    let analyticsFlush: Int
    let pushRegistration: Int
    let analyticsSync: Int

    /// Maximum total simulation time in milliseconds.
    private static let maxTotalMs = 5000

    init(from profile: SignpostProfile, speed: SimulationSpeed = .normal) {
        let multiplier = speed.rawValue

        func resolve(_ range: ClosedRange<Int>) -> Int {
            max(1, Int(Double(Int.random(in: range)) * multiplier))
        }

        earlyInit = resolve(profile.earlyInit)
        loadConfig = resolve(profile.loadConfig)
        featureFlags = resolve(profile.featureFlags)
        tokenRefresh = resolve(profile.tokenRefresh)
        authValidate = resolve(profile.authValidate)
        biometric = resolve(profile.biometric)
        migrationCheck = resolve(profile.migrationCheck)
        persistentStore = resolve(profile.persistentStore)
        cacheWarm = resolve(profile.cacheWarm)
        feedFetch = resolve(profile.feedFetch)
        feedResponse = resolve(profile.feedResponse)
        batchInsert = resolve(profile.batchInsert)
        calculateLayout = resolve(profile.calculateLayout)
        applyLayout = resolve(profile.applyLayout)
        drawCells = resolve(profile.drawCells)
        imageDecode = resolve(profile.imageDecode)
        imageResize = resolve(profile.imageResize)
        prefetchRequest = resolve(profile.prefetchRequest)
        analyticsFlush = resolve(profile.analyticsFlush)
        pushRegistration = resolve(profile.pushRegistration)
        analyticsSync = resolve(profile.analyticsSync)
    }

    /// Returns a duration with ±10% jitter applied to the base value.
    func jittered(_ baseMs: Int) -> Duration {
        let jitter = Double(baseMs) * Double.random(in: -0.1...0.1)
        let ms = max(1, baseMs + Int(jitter))
        return .milliseconds(ms)
    }
}
