import ActivityKit
import SwiftUI
import WidgetKit

private let accent = Color(red: 0.24, green: 0.32, blue: 0.86)

struct MeditationTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MeditationActivityAttributes.self) { context in
            LockScreenView(state: context.state)
                .activitySystemActionForegroundColor(.primary)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    HStack(spacing: 6) {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(accent)
                        Text("Meditation")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    remainingText(context.state)
                        .font(.title2)
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if context.state.isPaused {
                        Text("Paused")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        ProgressBar(state: context.state, total: context.attributes.totalSeconds)
                            .frame(height: 4)
                    }
                }
            } compactLeading: {
                Image(systemName: "bell.fill")
                    .foregroundStyle(accent)
            } compactTrailing: {
                remainingText(context.state)
                    .monospacedDigit()
            } minimal: {
                Image(systemName: "bell.fill")
                    .foregroundStyle(accent)
            }
            .widgetURL(URL(string: "meditationtimer://"))
        }
    }
}

@ViewBuilder
private func remainingText(_ state: MeditationActivityAttributes.ContentState) -> some View {
    if state.isPaused {
        Text(format(state.pausedRemaining))
    } else {
        Text(timerInterval: Date()...state.endDate, countsDown: true, showsHours: false)
    }
}

private func format(_ s: Int) -> String {
    let m = s / 60
    let r = s % 60
    return String(format: "%d:%02d", m, r)
}

private struct LockScreenView: View {
    let state: MeditationActivityAttributes.ContentState

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(accent.opacity(0.15))
                    .frame(width: 44, height: 44)
                Image(systemName: "bell.fill")
                    .font(.title3)
                    .foregroundStyle(accent)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Meditation")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Group {
                    if state.isPaused {
                        Text("\(format(state.pausedRemaining)) · Paused")
                    } else {
                        Text(timerInterval: Date()...state.endDate, countsDown: true, showsHours: false)
                    }
                }
                .font(.system(size: 28, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)
            }
            Spacer()
        }
        .padding()
    }
}

private struct ProgressBar: View {
    let state: MeditationActivityAttributes.ContentState
    let total: Int

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(.secondary.opacity(0.25))
                if state.isPaused {
                    Capsule()
                        .fill(accent)
                        .frame(width: geo.size.width * pausedFraction)
                } else {
                    // Remaining bar continuously shrinks from right to left.
                    // Using timer interval ensures no widget refresh is needed.
                    TimelineView(.periodic(from: .now, by: 1)) { _ in
                        let elapsed = max(0, Double(total) - state.endDate.timeIntervalSinceNow)
                        let f = max(0, min(1, elapsed / Double(total)))
                        Capsule()
                            .fill(accent)
                            .frame(width: geo.size.width * f)
                    }
                }
            }
        }
    }

    private var pausedFraction: CGFloat {
        let elapsed = max(0, total - state.pausedRemaining)
        return CGFloat(elapsed) / CGFloat(max(1, total))
    }
}
