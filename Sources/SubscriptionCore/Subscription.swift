import Foundation

public struct Cycle: Codable, Hashable, Sendable {
    public enum Unit: String, Codable, CaseIterable, Sendable {
        case day, week, month, year
    }

    public var count: Int
    public var unit: Unit

    public init(_ count: Int, _ unit: Unit) {
        self.count = max(1, count)
        self.unit = unit
    }
}

public enum Currency: String, Codable, CaseIterable, Sendable {
    case idr = "IDR", usd = "USD", krw = "KRW", cny = "CNY", jpy = "JPY"

    /// Order in the picker.
    public static let choices: [Currency] = [.usd, .idr, .krw, .cny, .jpy]

    /// The currency of the Mac's region, or dollars if it is not supported.
    public static func regional(_ code: String? = Locale.current.currency?.identifier) -> Currency {
        code.flatMap(Currency.init) ?? .usd
    }

    /// Yen and yuan both use "¥", so yuan is written "CN¥" to tell them apart.
    public var symbol: String {
        switch self {
        case .idr: "Rp"
        case .usd: "$"
        case .krw: "₩"
        case .cny: "CN¥"
        case .jpy: "¥"
        }
    }

    /// Yen and won have no decimals.
    public var allowsDecimals: Bool { self != .krw && self != .jpy }

    public var example: String {
        switch self {
        case .idr: "55.000"
        case .usd: "12.99"
        case .krw: "14,900"
        case .cny: "25.00"
        case .jpy: "1,480"
        }
    }

    public func name(_ lang: Language) -> String {
        lang.locale.localizedString(forCurrencyCode: rawValue) ?? rawValue
    }
}

public struct Subscription: Identifiable, Codable, Hashable, Sendable {
    public var id: UUID
    public var name: String
    public var amount: Decimal
    public var currency: Currency
    public var cycle: Cycle
    /// The first due date. Later periods are always counted from here,
    /// so a bill due on the 31st returns to the 31st after February.
    public private(set) var anchor: Day
    public private(set) var paidPeriods: Int
    public var payURL: String?
    /// Optional, such as a project. Shown only inside the app, never in the menu bar or in notifications.
    public var group: String?

    public init(id: UUID = UUID(), name: String, amount: Decimal, currency: Currency,
                cycle: Cycle, due: Day, payURL: String? = nil, group: String? = nil) {
        self.id = id
        self.name = name
        self.amount = amount
        self.currency = currency
        self.cycle = cycle
        self.anchor = due
        self.paidPeriods = 0
        self.payURL = payURL
        self.group = group
    }

    public var due: Day { anchor.adding(cycle.count * paidPeriods, cycle.unit) }

    /// Tells subscriptions with the same name apart: "VPS (Bonbil)". Only for places inside the app.
    public var fullName: String { group.map { "\(name) (\($0))" } ?? name }

    /// The groups in use, in alphabetical order.
    public static func groups(in subs: [Subscription]) -> [String] {
        Set(subs.compactMap(\.group)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    /// Cleans up typed text. "bonbil" joins an existing "Bonbil" instead of starting a second group.
    public static func group(from text: String, existing: [String]) -> String? {
        let name = text.trimmingCharacters(in: .whitespacesAndNewlines).prefix(30).trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return nil }
        return existing.first { $0.caseInsensitiveCompare(name) == .orderedSame } ?? name
    }

    public var link: URL? { payURL.flatMap(Self.normalizedURL) }

    /// Guard for files from outside: rejects values that the app itself could never create.
    var isValid: Bool {
        let unitDays = switch cycle.unit { case .day: 1; case .week: 7; case .month: 31; case .year: 366 }
        return !name.isEmpty && amount >= 0 && !amount.isNaN
            && (1...365).contains(cycle.count) && (0...100_000).contains(paidPeriods)
            && (1900...3000).contains(anchor.year)
            && cycle.count * paidPeriods * unitDays <= 366 * 1000
    }

    public mutating func markPaid() { paidPeriods += 1 }

    /// Starts a new count only if the schedule really changed.
    public mutating func reschedule(due newDue: Day, cycle newCycle: Cycle) {
        guard newDue != due || newCycle != cycle else { return }
        anchor = newDue
        paidPeriods = 0
        cycle = newCycle
    }

    /// Only http/https; "panel.example.com" is treated as https.
    public static func normalizedURL(_ text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let full = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard let parts = URLComponents(string: full),
              let scheme = parts.scheme?.lowercased(), ["http", "https"].contains(scheme),
              let host = parts.host, host.contains(".") || host == "localhost"
        else { return nil }
        return parts.url
    }
}

public enum Section: CaseIterable, Sendable {
    case overdue, today, week, later

    public init(due: Day, today: Day) {
        switch today.days(until: due) {
        case ..<0: self = .overdue
        case 0: self = .today
        case 1...7: self = .week
        default: self = .later
        }
    }
}
