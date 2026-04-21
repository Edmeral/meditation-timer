import SwiftUI
import AVFoundation
import ActivityKit
import UserNotifications

@main
struct MeditationTimerApp: App {
    private let notificationDelegate = NotificationDelegate()
    @StateObject private var sessionStore = SessionStore()

    init() {
        configureAudioSession()
        cleanupOrphanLiveActivities()
        UNUserNotificationCenter.current().delegate = notificationDelegate
        BellNotifier.requestAuthorization()
    }

    var body: some Scene {
        WindowGroup {
            SetupView()
                .environmentObject(sessionStore)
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

private final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification) async
        -> UNNotificationPresentationOptions {
        [.sound]
    }
}
