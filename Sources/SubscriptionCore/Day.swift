import Foundation

/// Tanggal kalender tanpa jam dan zona waktu, supaya jatuh tempo tidak bergeser saat zona waktu berubah.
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

    /// Penambahan bulan/tahun dijepit ke akhir bulan (31 Jan + 1 bulan = 28/29 Feb).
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

    /// 1 = Minggu … 7 = Sabtu.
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
        // Batas ini juga mencegah crash: Calendar mengembalikan nil untuk tahun yang terlalu besar.
        guard parts.count == 3, (1...9999).contains(parts[0]), (1...12).contains(parts[1]), (1...31).contains(parts[2]) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Tanggal tidak valid: \(text)")
        }
        let day = Day(parts[0], parts[1], parts[2])
        // Tolak tanggal yang tidak ada, misalnya 2026-02-31.
        guard Day(day.utcDate, timeZone: Self.utc.timeZone) == day else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "Tanggal tidak valid: \(text)")
        }
        self = day
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(description)
    }
}
