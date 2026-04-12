import SwiftUI

private let durations: [Int] = [1, 2, 3, 4, 5, 10, 15, 20, 25, 30, 45, 60, 90]

struct SetupView: View {
    @State private var selectedIndex: Int = 4
    @State private var intervalBell: IntervalBell = .none
    @State private var showRunning = false

    private var selectedMinutes: Int { durations[selectedIndex] }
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
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)

                Spacer(minLength: 30)

                Text("\(selectedMinutes)")
                    .font(.system(size: 72, weight: .semibold))
                    .contentTransition(.numericText(value: Double(selectedMinutes)))
                    .animation(.spring(duration: 0.3), value: selectedMinutes)

                Spacer(minLength: 30)

                BarPicker(count: durations.count, selectedIndex: $selectedIndex)
                    .frame(height: 240)
                    .padding(.horizontal, 30)

                Spacer(minLength: 30)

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

struct BarPicker: View {
    let count: Int
    @Binding var selectedIndex: Int

    private func heightFraction(for i: Int) -> CGFloat {
        let center = Double(count - 1) / 2.0
        let distance = abs(Double(i) - center)
        let sigma = Double(count) / 3.2
        let gaussian = exp(-(distance * distance) / (2 * sigma * sigma))
        return 0.25 + 0.75 * CGFloat(gaussian)
    }

    private func opacity(distanceFromSelected d: Int) -> Double {
        switch d {
        case 0: return 1.0
        case 1: return 0.7
        case 2: return 0.5
        case 3: return 0.35
        default: return 0.22
        }
    }

    var body: some View {
        GeometryReader { geo in
            HStack(alignment: .center, spacing: 0) {
                ForEach(0..<count, id: \.self) { i in
                    let h = heightFraction(for: i) * geo.size.height
                    let isSelected = i == selectedIndex
                    let dist = abs(i - selectedIndex)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(red: 0.24, green: 0.32, blue: 0.86).opacity(opacity(distanceFromSelected: dist)))
                        .frame(width: isSelected ? 8 : 6, height: h)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            withAnimation(.spring(duration: 0.25)) {
                                selectedIndex = i
                            }
                        }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let barWidth = geo.size.width / CGFloat(count)
                        let idx = Int((value.location.x / barWidth).rounded(.down))
                        let clamped = max(0, min(count - 1, idx))
                        if clamped != selectedIndex {
                            withAnimation(.spring(duration: 0.2)) {
                                selectedIndex = clamped
                            }
                        }
                    }
            )
        }
    }
}

#Preview { SetupView() }
