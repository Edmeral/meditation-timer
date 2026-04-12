import Foundation
import SwiftUI
import UIKit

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
    private var bellOffsets: [Int] = []
    private var firedBells = Set<Int>()

    func start(totalSeconds: Int, intervalBell: IntervalBell) {
        self.totalSeconds = totalSeconds
        self.remaining = totalSeconds
        self.endDate = Date().addingTimeInterval(TimeInterval(totalSeconds))
        self.bellOffsets = intervalBell.bellOffsets(totalSeconds: totalSeconds)
        self.firedBells.removeAll()
        self.isFinished = false
        self.isRunning = true
        UIApplication.shared.isIdleTimerDisabled = true
        bell.ring()
        scheduleTimer()
    }

    func pause() {
        guard isRunning else { return }
        isRunning = false
        pausedRemaining = remaining
        timer?.invalidate()
        timer = nil
    }

    func resume() {
        guard let paused = pausedRemaining else { return }
        remaining = paused
        endDate = Date().addingTimeInterval(TimeInterval(paused))
        pausedRemaining = nil
        isRunning = true
        scheduleTimer()
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isFinished = false
        remaining = 0
        pausedRemaining = nil
        UIApplication.shared.isIdleTimerDisabled = false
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
            checkBells()
        }
        if secs == 0 {
            finish()
        }
    }

    private func checkBells() {
        let elapsed = totalSeconds - remaining
        for offset in bellOffsets where offset <= elapsed && !firedBells.contains(offset) {
            firedBells.insert(offset)
            bell.ring()
        }
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isFinished = true
        UIApplication.shared.isIdleTimerDisabled = false
        bell.ring()
    }
}
