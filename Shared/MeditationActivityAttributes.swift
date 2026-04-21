import ActivityKit
import Foundation

struct MeditationActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var endDate: Date
        var isPaused: Bool
        var pausedRemaining: Int
    }

    var totalSeconds: Int
}
