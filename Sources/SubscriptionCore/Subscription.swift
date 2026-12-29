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

    /// Urutan di daftar pilihan.
    public static let choices: [Currency] = [.usd, .idr, .krw, .cny, .jpy]

    /// Mata uang wilayah Mac, atau dolar bila belum didukung.
    public static func regional(_ code: String? = Locale.current.currency?.identifier) -> Currency {
        code.flatMap(Currency.init) ?? .usd
    }

    /// Yen dan yuan sama-sama "¥", jadi yuan ditulis "CN¥" supaya tidak tertukar.
    public var symbol: String {
        switch self {
        case .idr: "Rp"
        case .usd: "$"
        case .krw: "₩"
        case .cny: "CN¥"
        case .jpy: "¥"
        }
    }

    /// Yen dan won tidak punya pecahan.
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
    /// Jatuh tempo awal. Periode berikutnya selalu dihitung dari sini,
    /// sehingga tagihan tanggal 31 kembali ke tanggal 31 setelah melewati Februari.
    public private(set) var anchor: Day
    public private(set) var paidPeriods: Int
    public var payURL: String?

    public init(id: UUID = UUID(), name: String, amount: Decimal, currency: Currency,
                cycle: Cycle, due: Day, payURL: String? = nil) {
        self.id = id
        self.name = name
        self.amount = amount
        self.currency = currency
        self.cycle = cycle
        self.anchor = due
        self.paidPeriods = 0
        self.payURL = payURL
    }

    public var due: Day { anchor.adding(cycle.count * paidPeriods, cycle.unit) }

    public var link: URL? { payURL.flatMap(Self.normalizedURL) }

    /// Pagar untuk file dari luar: menolak nilai yang tidak mungkin dibuat lewat aplikasi.
    var isValid: Bool {
        let unitDays = switch cycle.unit { case .day: 1; case .week: 7; case .month: 31; case .year: 366 }
        return !name.isEmpty && amount >= 0 && !amount.isNaN
            && (1...365).contains(cycle.count) && (0...100_000).contains(paidPeriods)
            && (1900...3000).contains(anchor.year)
            && cycle.count * paidPeriods * unitDays <= 366 * 1000
    }

    public mutating func markPaid() { paidPeriods += 1 }

    /// Hanya memulai hitungan baru bila jadwalnya benar-benar berubah.
    public mutating func reschedule(due newDue: Day, cycle newCycle: Cycle) {
        guard newDue != due || newCycle != cycle else { return }
        anchor = newDue
        paidPeriods = 0
        cycle = newCycle
    }

    /// Hanya http/https; "panel.contoh.com" dianggap https.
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
