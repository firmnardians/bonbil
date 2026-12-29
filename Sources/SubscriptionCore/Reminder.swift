import Foundation

public struct Reminder: Equatable, Sendable {
    public let id: String
    public let subscriptionID: UUID
    public let due: Day
    public let fireDay: Day
    public let title: String
    public let body: String

    public let hour: Int

    /// macOS membatasi jumlah notifikasi terjadwal per aplikasi; yang terdekat didahulukan.
    public static let limit = 60

    public static func plan(for subs: [Subscription], now: Date, preferences: Preferences,
                            timeZone: TimeZone = .current) -> [Reminder] {
        guard preferences.remindersEnabled else { return [] }
        let lang = preferences.language, hour = preferences.reminderHour
        return subs.flatMap { sub in
            preferences.reminderOffsets.compactMap { offset -> Reminder? in
                let fireDay = sub.due.adding(-offset, .day)
                guard fireDay.date(hour: hour, timeZone: timeZone) > now else { return nil }
                let title = switch offset {
                case 0: lang.remindToday(sub.name)
                case 1: lang.remindTomorrow(sub.name)
                default: lang.remindInDays(sub.name, offset)
                }
                return Reminder(
                    id: "\(sub.id.uuidString)|\(sub.due)|\(offset)",
                    subscriptionID: sub.id, due: sub.due, fireDay: fireDay, title: title,
                    body: "\(Money.format(sub.amount, sub.currency)) · \(Wording.date(sub.due, lang))", hour: hour)
            }
        }
        .sorted { ($0.fireDay, $0.id) < ($1.fireDay, $1.id) }
        .prefix(limit).map { $0 }
    }
}
