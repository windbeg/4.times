import Foundation
import EventKit

class CalendarManager {
    static let shared = CalendarManager()

    private let eventStore = EKEventStore()
    private var isAuthorized: Bool = false

    private init() {}

    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        eventStore.requestAccess(to: .event) { granted, error in
            DispatchQueue.main.async {
                self.isAuthorized = granted
                completion(granted, error)
            }
        }
    }

    func checkAuthorizationStatus() -> EKAuthorizationStatus {
        return EKEventStore.authorizationStatus(for: .event)
    }

    func fetchEvents(from startDate: Date, to endDate: Date) throws -> [CalendarEvent] {
        guard isAuthorized else {
            throw CalendarError.permissionDenied
        }

        let calendars = eventStore.calendars(for: .event)

        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let events = eventStore.events(matching: predicate)

        return events.compactMap { $0.toCalendarEvent() }
    }

    func fetchEventsForLastNDays(_ days: Int) throws -> [CalendarEvent] {
        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -days, to: endDate)!

        return try fetchEvents(from: startDate, to: endDate)
    }
}

enum CalendarError: LocalizedError {
    case permissionDenied
    case noEventsFound
    case fetchFailed(Error)

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "需要日历访问权限"
        case .noEventsFound:
            return "未找到事件"
        case .fetchFailed(let error):
            return "获取事件失败: \(error.localizedDescription)"
        }
    }
}
