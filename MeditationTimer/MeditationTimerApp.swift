import SwiftUI
import AVFoundation
import ActivityKit

@main
struct MeditationTimerApp: App {
    init() {
        configureAudioSession()
        cleanupOrphanLiveActivities()
    }

    var body: some Scene {
        WindowGroup {
            SetupView()
        }
    }

    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Audio session setup failed: \(error)")
        }
    }

    private func cleanupOrphanLiveActivities() {
        Task {
            for activity in Activity<MeditationActivityAttributes>.activities {
                await activity.end(nil, dismissalPolicy: .immediate)
            }
        }
    }
}
