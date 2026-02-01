import Foundation

class TimeFormatter {
    static let shared = TimeFormatter()

    private let numberFormatter: NumberFormatter
    private let dateFormatter: DateFormatter

    private init() {
        numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .none

        dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        dateFormatter.locale = Locale(identifier: "zh_CN")
    }

    func formatHours(_ hours: Double) -> String {
        let totalMinutes = Int(hours * 60)
        let h = totalMinutes / 60
        let m = totalMinutes % 60

        if h > 0 && m > 0 {
            return "\(h)小时\(m)分钟"
        } else if h > 0 {
            return "\(h)小时"
        } else {
            return "\(m)分钟"
        }
    }

    func formatDate(_ date: Date) -> String {
        return dateFormatter.string(from: date)
    }

    func formatMinutes(_ minutes: Int) -> String {
        let h = minutes / 60
        let m = minutes % 60

        if h > 0 && m > 0 {
            return "\(h)h \(m)m"
        } else if h > 0 {
            return "\(h)h"
        } else {
            return "\(m)m"
        }
    }
}
