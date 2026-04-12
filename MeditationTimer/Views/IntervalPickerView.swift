import SwiftUI

struct IntervalPickerView: View {
    @Binding var selection: IntervalBell
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            ForEach(IntervalBell.allCases) { bell in
                Button {
                    selection = bell
                    dismiss()
                } label: {
                    HStack {
                        Text(bell.label)
                            .foregroundStyle(.primary)
                        Spacer()
                        if bell == selection {
                            Image(systemName: "largecircle.fill.circle")
                                .foregroundStyle(Color(red: 0.24, green: 0.32, blue: 0.86))
                        } else {
                            Image(systemName: "circle")
                                .foregroundStyle(.secondary.opacity(0.35))
                        }
                    }
                }
                .listRowBackground(Color(.secondarySystemGroupedBackground))
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Interval Time")
        .navigationBarTitleDisplayMode(.inline)
    }
}
