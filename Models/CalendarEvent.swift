import Foundation
import EventKit

struct CalendarEvent {
    let eventID: String
    let title: String
    let calendarTitle: String
    let calendarColor: String
    let startDate: Date
    let endDate: Date
    let isAllDay: Bool

    var duration: TimeInterval {
        return endDate.timeIntervalSince(startDate)
    }
}

extension EKEvent {
    func toCalendarEvent() -> CalendarEvent {
        return CalendarEvent(
            eventID: eventIdentifier,
            title: title,
            calendarTitle: calendar.title,
            calendarColor: calendar.cgColor.hexString,
            startDate: startDate,
            endDate: endDate,
            isAllDay: isAllDay
        )
    }
}

extension CGColor {
    var hexString: String {
        return "#FF000000"
    }
}
