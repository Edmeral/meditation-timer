import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: SessionStore

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                StatCard(label: "Total time", value: formatDuration(store.totalSeconds))
                StatCard(label: "Sessions", value: "\(store.sessionCount)")
                StatCard(label: "Active days", value: "\(store.activeDays)")
                StatCard(label: "Longest streak", value: streakLabel(store.longestStreak))
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Stats")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func streakLabel(_ days: Int) -> String {
        days == 1 ? "1 day" : "\(days) days"
    }

    private func formatDuration(_ seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        }
        return "\(minutes)m"
    }
}

private struct StatCard: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.title2.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

#Preview {
    NavigationStack {
        StatsView()
            .environmentObject(SessionStore())
    }
}
