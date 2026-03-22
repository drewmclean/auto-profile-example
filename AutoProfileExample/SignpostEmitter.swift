import Foundation
import os

// MARK: - Subsystem Constants

enum SignpostSubsystem {
    static let appLifecycle = "com.example.autoprofile.lifecycle"
    static let networking = "com.example.autoprofile.networking"
    static let database = "com.example.autoprofile.database"
    static let rendering = "com.example.autoprofile.rendering"
    static let imageProcessing = "com.example.autoprofile.image-processing"
    static let auth = "com.example.autoprofile.auth"
    static let analytics = "com.example.autoprofile.analytics"
}

// MARK: - Category Constants

enum SignpostCategory {
    static let launch = "Launch"
    static let httpRequest = "HTTPRequest"
    static let httpResponse = "HTTPResponse"
    static let coreData = "CoreData"
    static let migration = "Migration"
    static let viewLayout = "ViewLayout"
    static let viewDraw = "ViewDraw"
    static let decode = "Decode"
    static let resize = "Resize"
    static let tokenRefresh = "TokenRefresh"
    static let login = "Login"
    static let sync = "Sync"
}

// MARK: - Signposters (one per subsystem + category pair)

enum Signposters {
    static let appLaunch = OSSignposter(subsystem: SignpostSubsystem.appLifecycle, category: SignpostCategory.launch)
    static let httpRequest = OSSignposter(subsystem: SignpostSubsystem.networking, category: SignpostCategory.httpRequest)
    static let httpResponse = OSSignposter(subsystem: SignpostSubsystem.networking, category: SignpostCategory.httpResponse)
    static let coreData = OSSignposter(subsystem: SignpostSubsystem.database, category: SignpostCategory.coreData)
    static let migration = OSSignposter(subsystem: SignpostSubsystem.database, category: SignpostCategory.migration)
    static let viewLayout = OSSignposter(subsystem: SignpostSubsystem.rendering, category: SignpostCategory.viewLayout)
    static let viewDraw = OSSignposter(subsystem: SignpostSubsystem.rendering, category: SignpostCategory.viewDraw)
    static let imageDecode = OSSignposter(subsystem: SignpostSubsystem.imageProcessing, category: SignpostCategory.decode)
    static let imageResize = OSSignposter(subsystem: SignpostSubsystem.imageProcessing, category: SignpostCategory.resize)
    static let tokenRefresh = OSSignposter(subsystem: SignpostSubsystem.auth, category: SignpostCategory.tokenRefresh)
    static let login = OSSignposter(subsystem: SignpostSubsystem.auth, category: SignpostCategory.login)
    static let analyticsSync = OSSignposter(subsystem: SignpostSubsystem.analytics, category: SignpostCategory.sync)
    static let poi = OSSignposter(subsystem: SignpostSubsystem.appLifecycle, category: .pointsOfInterest)
}

// MARK: - Signpost Helpers

/// Runs a signposted interval around an async sleep to simulate real work.
func signpostedInterval(
    _ signposter: OSSignposter,
    name: StaticString,
    message: String? = nil,
    duration: Duration
) async {
    let id = signposter.makeSignpostID()
    let state: OSSignpostIntervalState
    if let message {
        state = signposter.beginInterval(name, id: id, "\(message)")
    } else {
        state = signposter.beginInterval(name, id: id)
    }
    try? await Task.sleep(for: duration)
    if let message {
        signposter.endInterval(name, state, "\(message)")
    } else {
        signposter.endInterval(name, state)
    }
}
