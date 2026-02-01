import Foundation
import EventKit

class CalendarManager {
    static let shared = CalendarManager()

    private let eventStore = EKEventStore()
    private var isAuthorized: Bool = false
    private var isInitialized: Bool = false

    private init() {
        initializeAuthorization()
    }

    private func initializeAuthorization() {
        let status = EKEventStore.authorizationStatus(for: .event)
        isAuthorized = (status == .authorized || status == .fullAccess || status == .writeOnly)
        isInitialized = true
        print("CalendarManager initialized with authorization status: \(status), isAuthorized: \(isAuthorized)")
    }

    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        print("CalendarManager.requestAuthorization: requesting access...")

        // First check current authorization status
        checkAuthorizationStatus()

        // If already authorized, return success immediately
        if isAuthorized {
            print("CalendarManager.requestAuthorization: already authorized, returning success")
            completion(true, nil)
            return
        }

        // Otherwise, request authorization
        if #available(macOS 14.0, *) {
            print("CalendarManager.requestAuthorization: using requestFullAccessToEvents")
            eventStore.requestFullAccessToEvents { granted, error in
                DispatchQueue.main.async {
                    print("CalendarManager.requestAuthorization: granted = \(granted), error = \(String(describing: error))")
                    self.isAuthorized = granted
                    completion(granted, error)
                }
            }
        } else {
            print("CalendarManager.requestAuthorization: using legacy requestAccess")
            eventStore.requestAccess(to: .event) { granted, error in
                DispatchQueue.main.async {
                    print("CalendarManager.requestAuthorization: granted = \(granted), error = \(String(describing: error))")
                    self.isAuthorized = granted
                    completion(granted, error)
                }
            }
        }
    }

    func checkAuthorizationStatus() -> EKAuthorizationStatus {
        let status = EKEventStore.authorizationStatus(for: .event)
        isAuthorized = (status == .authorized || status == .fullAccess || status == .writeOnly)
        print("CalendarManager.checkAuthorizationStatus: status = \(status), isAuthorized = \(isAuthorized)")
        return status
    }

    func fetchEvents(from startDate: Date, to endDate: Date) throws -> [CalendarEvent] {
        print("CalendarManager.fetchEvents: called")
        print("CalendarManager.fetchEvents: isAuthorized before check = \(isAuthorized)")
        checkAuthorizationStatus()
        print("CalendarManager.fetchEvents: isAuthorized after check = \(isAuthorized)")

        guard isAuthorized else {
            print("CalendarManager.fetchEvents: throwing permissionDenied error")
            throw CalendarError.permissionDenied
        }

        let calendars = eventStore.calendars(for: .event)

        let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
        let events = eventStore.events(matching: predicate)

        print("CalendarManager.fetchEvents: fetched \(events.count) events")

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
