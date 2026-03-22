import Foundation

/// Configurable timing ranges for all signpost intervals.
/// Each value is a `ClosedRange<Int>` representing milliseconds.
/// Change these values and commit to create distinct performance profiles.
struct SignpostProfile {
    // MARK: - Early Init
    var earlyInit: ClosedRange<Int> = 60...100
    var loadConfig: ClosedRange<Int> = 25...45
    var featureFlags: ClosedRange<Int> = 35...65

    // MARK: - Auth
    var tokenRefresh: ClosedRange<Int> = 80...120
    var authValidate: ClosedRange<Int> = 200...300
    var biometric: ClosedRange<Int> = 180...220

    // MARK: - Data Layer
    var migrationCheck: ClosedRange<Int> = 50...80
    var persistentStore: ClosedRange<Int> = 160...220
    var cacheWarm: ClosedRange<Int> = 40...80
    var feedFetch: ClosedRange<Int> = 250...350
    var feedResponse: ClosedRange<Int> = 30...45
    var batchInsert: ClosedRange<Int> = 35...55

    // MARK: - Rendering
    var calculateLayout: ClosedRange<Int> = 20...40
    var applyLayout: ClosedRange<Int> = 15...25
    var drawCells: ClosedRange<Int> = 30...50

    // MARK: - Image Pipeline
    var imageDecode: ClosedRange<Int> = 8...20
    var imageResize: ClosedRange<Int> = 5...12

    // MARK: - Background Work
    var prefetchRequest: ClosedRange<Int> = 120...180
    var analyticsFlush: ClosedRange<Int> = 60...100
    var pushRegistration: ClosedRange<Int> = 40...80
    var analyticsSync: ClosedRange<Int> = 150...250

    // MARK: - Presets

    static let baseline = SignpostProfile()

    static let regression = SignpostProfile(
        authValidate: 200...280,
        persistentStore: 150...200,
        feedFetch: 300...500,
        batchInsert: 80...120
    )

    static let optimized = SignpostProfile(
        tokenRefresh: 10...20,
        cacheWarm: 15...30,
        imageDecode: 5...15,
        imageResize: 5...15
    )
}
