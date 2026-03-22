import Foundation

/// Global speed multiplier applied to all signpost durations.
/// Orthogonal to profile presets: preset controls relative balance,
/// speed controls absolute scale.
enum SimulationSpeed: Double {
    case fast = 0.5      // Half durations — quick CI runs
    case normal = 1.0    // As-designed
    case slow = 2.0      // Double — simulate loaded device
    case crawl = 3.0     // Triple — stress test (clamped to 5s total)
}
