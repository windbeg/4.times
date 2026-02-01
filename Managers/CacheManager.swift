import Foundation

class CacheManager {
    static let shared = CacheManager()

    private let userDefaults = UserDefaults.standard
    private let cacheKey = "cachedEvents"
    private let cacheTimestampKey = "cacheTimestamp"
    private let cacheExpiration: TimeInterval = 3600

    private init() {}

    func saveEvents(_ events: [CalendarEvent]) {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(events)
            userDefaults.set(data, forKey: cacheKey)
            userDefaults.set(Date().timeIntervalSince1970, forKey: cacheTimestampKey)
        } catch {
            print("Failed to cache events: \(error)")
        }
    }

    func loadEvents() -> [CalendarEvent]? {
        guard let data = userDefaults.data(forKey: cacheKey) else {
            return nil
        }

        guard let timestamp = userDefaults.double(forKey: cacheTimestampKey) as Double?,
              Date().timeIntervalSince1970 - timestamp < cacheExpiration else {
            return nil
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode([CalendarEvent].self, from: data)
        } catch {
            print("Failed to decode cached events: \(error)")
            return nil
        }
    }

    func isCacheValid() -> Bool {
        guard let timestamp = userDefaults.double(forKey: cacheTimestampKey) as Double? else {
            return false
        }
        return Date().timeIntervalSince1970 - timestamp < cacheExpiration
    }

    func clearCache() {
        userDefaults.removeObject(forKey: cacheKey)
        userDefaults.removeObject(forKey: cacheTimestampKey)
    }
}

extension CalendarEvent: Codable {
    enum CodingKeys: String, CodingKey {
        case eventID, title, calendarTitle, calendarColor, startDate, endDate, isAllDay
    }
}
