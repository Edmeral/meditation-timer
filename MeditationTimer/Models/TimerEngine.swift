import Foundation
import SwiftUI
import UIKit
import ActivityKit

@MainActor
final class TimerEngine: ObservableObject {
    @Published private(set) var remaining: Int = 0
    @Published private(set) var isRunning = false
    @Published private(set) var isFinished = false

    private var totalSeconds: Int = 0
    private var endDate: Date?
    private var pausedRemaining: Int?
    private var timer: Timer?
    private let bell = BellPlayer()
    private let notifier = BellNotifier()
    private var bellOffsets: [Int] = []
    private var activity: Activity<MeditationActivityAttributes>?

    func start(totalSeconds: Int, intervalBell: IntervalBell) {
        self.totalSeconds = totalSeconds
        self.remaining = totalSeconds
        self.endDate = Date().addingTimeInterval(TimeInterval(totalSeconds))
        self.bellOffsets = intervalBell.bellOffsets(totalSeconds: totalSeconds)
        self.isFinished = false
        self.isRunning = true
        UIApplication.shared.isIdleTimerDisabled = true
        bell.ring()
        scheduleTimer()
        notifier.scheduleBells(intervalOffsets: bellOffsets, finishAfter: totalSeconds)
        startLiveActivity()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        pausedRemaining = remaining
        timer?.invalidate()
        timer = nil
        notifier.cancelAll()
        updateLiveActivity()
    }

    func resume() {
        guard let paused = pausedRemaining else { return }
        remaining = paused
        endDate = Date().addingTimeInterval(TimeInterval(paused))
        pausedRemaining = nil
        isRunning = true
        scheduleTimer()
        let elapsed = totalSeconds - paused
        let remainingOffsets = bellOffsets.compactMap { $0 > elapsed ? $0 - elapsed : nil }
        notifier.scheduleBells(intervalOffsets: remainingOffsets, finishAfter: paused)
        updateLiveActivity()
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isFinished = false
        remaining = 0
        pausedRemaining = nil
        UIApplication.shared.isIdleTimerDisabled = false
        notifier.cancelAll()
        endLiveActivity()
    }

    private func scheduleTimer() {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        guard let endDate else { return }
        let secs = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
        if secs != remaining {
            remaining = secs
        }
        if secs == 0 {
            finish()
        }
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isFinished = true
        UIApplication.shared.isIdleTimerDisabled = false
        endLiveActivity()
    }

    // MARK: - Live Activity

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        guard let endDate else { return }
        let attrs = MeditationActivityAttributes(totalSeconds: totalSeconds)
        let state = MeditationActivityAttributes.ContentState(
            endDate: endDate,
            isPaused: false,
            pausedRemaining: remaining
        )
        do {
            activity = try Activity.request(
                attributes: attrs,
                content: ActivityContent(state: state, staleDate: nil),
                pushType: nil
            )
        } catch {
            print("Live Activity request failed: \(error)")
        }
    }

    private func updateLiveActivity() {
        guard let activity else { return }
        let state = MeditationActivityAttributes.ContentState(
            endDate: endDate ?? Date(),
            isPaused: !isRunning,
            pausedRemaining: isRunning ? remaining : (pausedRemaining ?? remaining)
        )
        Task {
            await activity.update(ActivityContent(state: state, staleDate: nil))
        }
    }

    private func endLiveActivity() {
        guard let activity else { return }
        let finalState = MeditationActivityAttributes.ContentState(
            endDate: Date(),
            isPaused: false,
            pausedRemaining: 0
        )
        Task {
            await activity.end(
                ActivityContent(state: finalState, staleDate: nil),
                dismissalPolicy: .immediate
            )
        }
        self.activity = nil
    }
}
