import Foundation
import UserNotifications

@MainActor
final class BellNotifier {
    private static let soundName = "bell.caf"
    private static let intervalIdPrefix = "bell-interval-"
    private static let finishId = "bell-finish"

    private var scheduledIds: [String] = []

    static func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    func scheduleBells(intervalOffsets: [Int], finishAfter: Int) {
        cancelAll()
        let center = UNUserNotificationCenter.current()
        var ids: [String] = []
        for offset in intervalOffsets where offset > 0 {
            let id = Self.intervalIdPrefix + String(offset)
            let request = makeRequest(id: id, delay: Double(offset), body: "Interval bell")
            center.add(request)
            ids.append(id)
        }
        if finishAfter > 0 {
            let id = Self.finishId
            let request = makeRequest(id: id, delay: Double(finishAfter), body: "Session complete")
            center.add(request)
            ids.append(id)
        }
        scheduledIds = ids
    }

    func cancelAll() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: scheduledIds)
        center.removeDeliveredNotifications(withIdentifiers: scheduledIds)
        scheduledIds.removeAll()
    }

    private func makeRequest(id: String, delay: Double, body: String) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Meditation"
        content.body = body
        content.sound = UNNotificationSound(named: UNNotificationSoundName(Self.soundName))
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(delay, 0.1), repeats: false)
        return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
    }
}
