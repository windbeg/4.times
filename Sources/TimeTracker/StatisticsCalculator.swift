import Foundation

class StatisticsCalculator {

    func calculateStatistics(events: [CalendarEvent]) -> [TimeStatistics] {
        var groupedEvents: [String: [(CalendarEvent, TimeInterval)]] = [:]

        for event in events {
            let duration = event.isAllDay ? 28800 : event.duration

            if groupedEvents[event.calendarTitle] == nil {
                groupedEvents[event.calendarTitle] = []
            }
            groupedEvents[event.calendarTitle]?.append((event, duration))
        }

        var statistics: [TimeStatistics] = []

        for (calendarTitle, eventsWithDuration) in groupedEvents {
            let totalSeconds = eventsWithDuration.reduce(0) { $0 + $1.1 }
            let eventCount = eventsWithDuration.count
            let calendarColor = eventsWithDuration.first?.0.calendarColor ?? "#FF000000"

            let stat = TimeStatistics(
                calendarTitle: calendarTitle,
                calendarColor: calendarColor,
                totalSeconds: totalSeconds,
                eventCount: eventCount
            )
            statistics.append(stat)
        }

        return statistics.sorted { $0.totalHours > $1.totalHours }
    }

    func calculateTotalHours(statistics: [TimeStatistics]) -> Double {
        return statistics.reduce(0) { $0 + $1.totalHours }
    }

    func createStatisticsResult(timeRange: TimeRange, events: [CalendarEvent]) -> StatisticsResult {
        let statistics = calculateStatistics(events: events)
        let totalHours = calculateTotalHours(statistics: statistics)

        return StatisticsResult(
            timeRange: timeRange,
            statistics: statistics,
            totalHours: totalHours
        )
    }
}
