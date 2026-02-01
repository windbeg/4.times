import Foundation
import EventKit

struct CalendarEvent: Codable {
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

    enum CodingKeys: String, CodingKey {
        case eventID, title, calendarTitle, calendarColor, startDate, endDate, isAllDay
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
        guard let colorSpace = colorSpace,
              let components = components,
              components.count >= 3 else {
            return "#00000000"
        }

        let r = Int(components[0] * 255)
        let g = Int(components[1] * 255)
        let b = Int(components[2] * 255)
        let a = components.count > 3 ? Int(components[3] * 255) : 255

        return String(format: "#%02X%02X%02X%02X", r, g, b, a)
    }
}
