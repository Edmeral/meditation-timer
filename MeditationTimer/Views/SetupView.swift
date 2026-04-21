import SwiftUI
import UIKit

struct SetupView: View {
    @AppStorage("selectedMinutes") private var selectedMinutes: Int = 5
    @AppStorage("intervalBell") private var intervalBell: IntervalBell = .none
    @State private var showRunning = false

    private var totalSeconds: Int { selectedMinutes * 60 }

    private var finishTimeString: String {
        let end = Date().addingTimeInterval(TimeInterval(totalSeconds))
        let f = DateFormatter()
        f.timeStyle = .short
        return f.string(from: end)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Button { } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.primary)
                    }
                    .disabled(true)
                    .opacity(0.5)
                    Spacer()
                    NavigationLink {
                        StatsView()
                    } label: {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.primary)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)

                Spacer(minLength: 30)

                Text("\(selectedMinutes)")
                    .font(.system(size: 72, weight: .semibold))
                    .contentTransition(.numericText(value: Double(selectedMinutes)))
                    .animation(.spring(duration: 0.25), value: selectedMinutes)

                Text(selectedMinutes == 1 ? "minute" : "minutes")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)

                Spacer(minLength: 20)

                RulerPicker(value: $selectedMinutes, range: 1...90)
                    .frame(height: 96)
                    .padding(.horizontal, 0)

                Spacer(minLength: 20)

                Button(action: { showRunning = true }) {
                    Text("Begin")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(Color(red: 0.24, green: 0.32, blue: 0.86))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)

                NavigationLink {
                    IntervalPickerView(selection: $intervalBell)
                } label: {
                    HStack(spacing: 4) {
                        Text(intervalBell.label)
                            .foregroundStyle(.primary)
                            .font(.subheadline)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 16)
                }

                Spacer()

                Text("Timer finishes at \(finishTimeString)")
                    .font(.subheadline)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .navigationDestination(isPresented: $showRunning) {
                RunningView(totalSeconds: totalSeconds, intervalBell: intervalBell)
            }
        }
    }
}

struct RulerPicker: View {
    @Binding var value: Int
    let range: ClosedRange<Int>

    private let tickSpacing: CGFloat = 14
    private let accent = Color(red: 0.24, green: 0.32, blue: 0.86)

    @State private var dragAnchorValue: Int?
    @State private var lastHapticValue: Int = 0

    var body: some View {
        GeometryReader { geo in
            let centerX = geo.size.width / 2

            ZStack(alignment: .topLeading) {
                ForEach(Array(range), id: \.self) { minute in
                    TickMark(
                        minute: minute,
                        isMajor: minute % 5 == 0,
                        distanceFromCenter: CGFloat(abs(minute - value))
                    )
                    .frame(width: 24)
                    .offset(
                        x: centerX + CGFloat(minute - value) * tickSpacing - 12,
                        y: 6
                    )
                }

                // Top caret (triangle pointing down)
                Path { p in
                    p.move(to: CGPoint(x: centerX, y: 6))
                    p.addLine(to: CGPoint(x: centerX - 6, y: 0))
                    p.addLine(to: CGPoint(x: centerX + 6, y: 0))
                    p.closeSubpath()
                }
                .fill(accent)

                // Center vertical line
                Rectangle()
                    .fill(accent)
                    .frame(width: 3, height: 54)
                    .offset(x: centerX - 1.5, y: 6)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .clipped()
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        if dragAnchorValue == nil {
                            dragAnchorValue = value
                            lastHapticValue = value
                        }
                        let deltaMinutes = -g.translation.width / tickSpacing
                        let raw = CGFloat(dragAnchorValue!) + deltaMinutes
                        let newValue = Int(raw.rounded())
                        let clamped = min(max(newValue, range.lowerBound), range.upperBound)
                        if clamped != value {
                            value = clamped
                            if clamped != lastHapticValue {
                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                lastHapticValue = clamped
                            }
                        }
                    }
                    .onEnded { _ in
                        dragAnchorValue = nil
                    }
            )
        }
    }
}

private struct TickMark: View {
    let minute: Int
    let isMajor: Bool
    let distanceFromCenter: CGFloat

    private var scale: CGFloat {
        0.35 + 1.15 * exp(-pow(distanceFromCenter, 2) / 20.0)
    }

    var body: some View {
        VStack(spacing: 4) {
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.primary.opacity(isMajor ? 0.55 : 0.22))
                .frame(width: isMajor ? 2 : 1, height: isMajor ? 42 : 22)
            if isMajor {
                Text("\(minute)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            } else {
                Color.clear.frame(height: 14)
            }
        }
        .scaleEffect(scale, anchor: .top)
    }
}

#Preview { SetupView() }
