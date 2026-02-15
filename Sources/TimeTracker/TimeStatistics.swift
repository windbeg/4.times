import Foundation

struct TimeStatistics: Identifiable, Hashable {
    let id = UUID()
    let calendarTitle: String
    let calendarColor: String
    let totalHours: Double
    let totalMinutes: Int
    let eventCount: Int

    init(calendarTitle: String, calendarColor: String, totalSeconds: TimeInterval, eventCount: Int) {
        self.calendarTitle = calendarTitle
        self.calendarColor = calendarColor
        self.totalHours = totalSeconds / 3600.0
        self.totalMinutes = Int(totalSeconds / 60)
        self.eventCount = eventCount
    }

    var formattedTime: String {
        let hours = Int(totalHours)
        let minutes = totalMinutes % 60
        return "\(hours)小时\(minutes)分钟"
    }
}

struct StatisticsResult {
    let timeRange: TimeRange
    let statistics: [TimeStatistics]
    let totalHours: Double

    var totalFormattedTime: String {
        let hours = Int(totalHours)
        let minutes = Int((totalHours - Double(hours)) * 60)
        return "\(hours)小时\(minutes)分钟"
    }
}

enum TimeRange: Int, CaseIterable {
    case threeDays = 3
    case sevenDays = 7
    case fourteenDays = 14
    case thirtyDays = 30

    var displayName: String {
        switch self {
        case .threeDays: return "3天"
        case .sevenDays: return "7天"
        case .fourteenDays: return "14天"
        case .thirtyDays: return "30天"
        }
    }

    var numberOfDays: Int { rawValue }
}
