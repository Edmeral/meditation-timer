import Foundation

struct SessionRecord: Codable, Hashable {
    let startDate: Date
    let duration: Int
}

@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var sessions: [SessionRecord] = []

    private let key = "completedSessions"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        load()
    }

    func record(_ session: SessionRecord) {
        sessions.append(session)
        save()
    }

    private func load() {
        guard let data = defaults.data(forKey: key),
              let decoded = try? JSONDecoder().decode([SessionRecord].self, from: data) else {
            return
        }
        sessions = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(sessions) else { return }
        defaults.set(data, forKey: key)
    }

    // MARK: - Stats

    var totalSeconds: Int {
        sessions.reduce(0) { $0 + $1.duration }
    }

    var sessionCount: Int {
        sessions.count
    }

    var activeDays: Int {
        uniqueDays.count
    }

    var longestStreak: Int {
        let days = uniqueDays.sorted()
        guard !days.isEmpty else { return 0 }
        let cal = Calendar.current
        var longest = 1
        var current = 1
        for i in 1..<days.count {
            if let next = cal.date(byAdding: .day, value: 1, to: days[i - 1]),
               cal.isDate(next, inSameDayAs: days[i]) {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }
        return longest
    }

    private var uniqueDays: Set<Date> {
        let cal = Calendar.current
        return Set(sessions.map { cal.startOfDay(for: $0.startDate) })
    }
}
