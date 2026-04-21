import SwiftUI

struct RunningView: View {
    let totalSeconds: Int
    let intervalBell: IntervalBell
    @StateObject private var engine = TimerEngine()
    @EnvironmentObject private var store: SessionStore
    @Environment(\.dismiss) private var dismiss
    @State private var didStart = false
    @State private var sessionStart: Date?
    @State private var didRecord = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            Text(timeString(engine.remaining))
                .font(.system(size: 84, weight: .light, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.primary)

            if engine.isFinished {
                Text("Session complete")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .padding(.top, 12)
            }

            Spacer()

            Button(action: primaryAction) {
                Text(primaryLabel)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(Color(red: 0.24, green: 0.32, blue: 0.86))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 20)

            Button("End Session") {
                engine.cancel()
                dismiss()
            }
            .foregroundStyle(.secondary)
            .padding(.vertical, 18)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .onAppear {
            guard !didStart else { return }
            didStart = true
            sessionStart = Date()
            engine.start(totalSeconds: totalSeconds, intervalBell: intervalBell)
        }
        .onChange(of: engine.isFinished) { _, finished in
            guard finished, !didRecord, let start = sessionStart else { return }
            didRecord = true
            store.record(SessionRecord(startDate: start, duration: totalSeconds))
        }
        .onDisappear {
            engine.cancel()
        }
    }

    private var primaryLabel: String {
        if engine.isFinished { return "Done" }
        return engine.isRunning ? "Pause" : "Resume"
    }

    private func primaryAction() {
        if engine.isFinished {
            dismiss()
        } else if engine.isRunning {
            engine.pause()
        } else {
            engine.resume()
        }
    }

    private func timeString(_ s: Int) -> String {
        let m = s / 60
        let r = s % 60
        return String(format: "%d:%02d", m, r)
    }
}
