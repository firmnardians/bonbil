import Foundation

/// A calendar date without time or time zone, so due dates do not shift when the time zone changes.
public struct Day: Hashable, Comparable, Codable, Sendable, CustomStringConvertible {
    public let year: Int
    public let month: Int
    public let day: Int

    public init(_ year: Int, _ month: Int, _ day: Int) {
        self.year = year
        self.month = month
        self.day = day
    }

    public init(_ date: Date, timeZone: TimeZone = .current) {
        let c = Self.gregorian(timeZone).dateComponents([.year, .month, .day], from: date)
        self.init(c.year!, c.month!, c.day!)
    }

    public static var today: Day { Day(Date()) }

    private static func gregorian(_ timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    private static let utc = gregorian(TimeZone(secondsFromGMT: 0)!)

    public func date(hour: Int = 0, timeZone: TimeZone = .current) -> Date {
        Self.gregorian(timeZone).date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    private var utcDate: Date { date(timeZone: Self.utc.timeZone) }

    /// Adding months or years clamps to the end of the month (31 Jan + 1 month = 28/29 Feb).
    public func adding(_ value: Int, _ unit: Cycle.Unit) -> Day {
        let result: Date
        switch unit {
        case .day: result = Self.utc.date(byAdding: .day, value: value, to: utcDate)!
        case .week: result = Self.utc.date(byAdding: .day, value: value * 7, to: utcDate)!
        case .month: result = Self.utc.date(byAdding: .month, value: value, to: utcDate)!
        case .year: result = Self.utc.date(byAdding: .year, value: value, to: utcDate)!
        }
        return Day(result, timeZone: Self.utc.timeZone)
    }

    /// 1 = Sunday … 7 = Saturday.
    public var weekday: Int { Self.utc.component(.weekday, from: utcDate) }

    public func days(until other: Day) -> Int {
        Self.utc.dateComponents([.day], from: utcDate, to: other.utcDate).day!
    }

    public static func < (a: Day, b: Day) -> Bool {
        (a.year, a.month, a.day) < (b.year, b.month, b.day)
    }

    public var description: String { String(format: "%04d-%02d-%02d", year, month, day) }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let parts = text.split(separator: "-").compactMap { Int($0) }
        // This limit also prevents a crash: Calendar returns nil for years that are too large.
        guard parts.count == 3, (1...9999).contains(parts[0]), (1...12).contains(parts[1]), (1...31).contains(parts[2]) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(text)")
        }
        let day = Day(parts[0], parts[1], parts[2])
        // Reject dates that do not exist, such as 2026-02-31.
        guard Day(day.utcDate, timeZone: Self.utc.timeZone) == day else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Invalid date: \(text)")
        }
        self = day
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}
