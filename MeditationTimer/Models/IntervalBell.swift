import Foundation

enum IntervalBell: String, CaseIterable, Identifiable {
    case none
    case everyMinute
    case every2Minutes
    case every5Minutes
    case every10Minutes
    case every15Minutes
    case halfway

    var id: String { rawValue }

    var label: String {
        switch self {
        case .none: return "No Interval Bell"
        case .everyMinute: return "Every Minute"
        case .every2Minutes: return "Every 2 Minutes"
        case .every5Minutes: return "Every 5 Minutes"
        case .every10Minutes: return "Every 10 Minutes"
        case .every15Minutes: return "Every 15 Minutes"
        case .halfway: return "Halfway"
        }
    }

    func bellOffsets(totalSeconds: Int) -> [Int] {
        switch self {
        case .none:
            return []
        case .everyMinute:
            return stride(from: 60, to: totalSeconds, by: 60).map { $0 }
        case .every2Minutes:
            return stride(from: 120, to: totalSeconds, by: 120).map { $0 }
        case .every5Minutes:
            return stride(from: 300, to: totalSeconds, by: 300).map { $0 }
        case .every10Minutes:
            return stride(from: 600, to: totalSeconds, by: 600).map { $0 }
        case .every15Minutes:
            return stride(from: 900, to: totalSeconds, by: 900).map { $0 }
        case .halfway:
            let half = totalSeconds / 2
            return (half > 0 && half < totalSeconds) ? [half] : []
        }
    }
}
