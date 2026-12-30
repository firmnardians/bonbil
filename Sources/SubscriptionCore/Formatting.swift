import Foundation

public enum Money {
    public static func format(_ amount: Decimal, _ currency: Currency) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.locale = Locale(identifier: currency == .idr ? "id_ID" : "en_US")
        var source = amount
        var whole = Decimal()
        NSDecimalRound(&whole, &source, 0, .down)
        f.minimumFractionDigits = whole == amount ? 0 : 2
        f.maximumFractionDigits = 2
        let number = f.string(from: amount as NSDecimalNumber) ?? "\(amount)"
        return currency.symbol + (currency == .idr ? " " : "") + number
    }

    /// Accepts "350000", "350.000", "Rp 350.000", "12.50", "12,50", "1,200.50".
    /// A last separator followed by 1–2 digits is the decimal point; the others separate thousands.
    public static func parse(_ text: String, _ currency: Currency = .usd) -> Decimal? {
        // Japanese, Chinese and Korean keyboards can produce full-width digits: １，４８０.
        var s = (text.applyingTransform(.fullwidthToHalfwidth, reverse: false) ?? text).lowercased()
        for token in ["rp", "us$", "$", "₩", "원", "cn¥", "¥", "￥", "円", "元", " ", "\u{00a0}"] { s = s.replacingOccurrences(of: token, with: "") }
        guard !s.isEmpty, s.allSatisfy({ ("0"..."9").contains($0) || $0 == "." || $0 == "," }),
              s.first!.isNumber, s.last!.isNumber else { return nil }
        if let i = s.lastIndex(where: { $0 == "." || $0 == "," }) {
            let tail = s[s.index(after: i)...]
            let head = s[..<i].filter(\.isNumber)
            s = tail.count <= 2 ? "\(head).\(tail)" : head + tail
        }
        guard s.count <= 15 else { return nil }
        guard let value = Decimal(string: s, locale: Locale(identifier: "en_US_POSIX")) else { return nil }
        if !currency.allowsDecimals {
            var source = value, whole = Decimal()
            NSDecimalRound(&whole, &source, 0, .down)
            guard whole == value else { return nil }
        }
        return value
    }

    /// Currencies are never mixed: "Rp 350.000 + $12".
    public static func total(_ subs: [Subscription]) -> String {
        Currency.allCases.compactMap { currency in
            let items = subs.filter { $0.currency == currency }
            return items.isEmpty ? nil : format(items.reduce(0) { $0 + $1.amount }, currency)
        }.joined(separator: " + ")
    }
}

public enum Wording {
    public static func relative(_ due: Day, today: Day, _ lang: Language) -> String {
        switch today.days(until: due) {
        case let n where n < 0: lang.daysLate(-n)
        case 0: lang.today
        case 1: lang.tomorrow
        case let n: lang.inDays(n)
        }
    }

    /// The date order follows the language: 30 Dec 2026, 2026年12月30日.
    private static func format(_ day: Day, _ template: String, _ lang: Language) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = lang.locale
        f.setLocalizedDateFormatFromTemplate(template)
        return f.string(from: day.date(hour: 12))
    }

    public static func date(_ day: Day, _ lang: Language) -> String { format(day, "dMMMyyyy", lang) }
    public static func longDate(_ day: Day, _ lang: Language) -> String { format(day, "EEEEdMMMMyyyy", lang) }
    public static func month(_ day: Day, _ lang: Language) -> String { format(day, "MMMMyyyy", lang) }

    /// "Mar", for small places such as charts.
    public static func shortMonth(_ day: Day, _ lang: Language) -> String { format(day, "LLL", lang) }
    public static func monthName(_ day: Day, _ lang: Language) -> String { format(day, "LLLL", lang) }
    /// Without the year, for places that already show it.
    public static func shortDate(_ day: Day, _ lang: Language) -> String { format(day, "EEEdMMM", lang) }

    /// "$24 / month", "Rp 540.000 / 3 tahun" (in Indonesian).
    public static func price(_ sub: Subscription, _ lang: Language) -> String {
        let cycle = sub.cycle.count == 1 ? lang.unitName(sub.cycle.unit) : lang.duration(sub.cycle.count, sub.cycle.unit)
        return "\(Money.format(sub.amount, sub.currency)) / \(cycle)"
    }

    public static func section(_ section: Section, _ lang: Language) -> String {
        switch section {
        case .overdue: lang.overdue
        case .today: lang.today
        case .week: lang.next7Days
        case .later: lang.later
        }
    }

    public static func headline(_ subs: [Subscription], today: Day, _ lang: Language) -> String {
        guard !subs.isEmpty else { return lang.noSubscriptions }
        let n = subs.filter { $0.due <= today }.count
        return n > 0 ? lang.billsToPay(n) : lang.nothingDueToday
    }

    /// What Bonbil says on the Home page.
    public static func remark(_ subs: [Subscription], today: Day, _ lang: Language) -> String {
        switch Mood(subscriptions: subs, today: today) {
        case .happy: lang.remarkEmpty
        case .grumpy: lang.remarkLate(subs.filter { $0.due < today }.count)
        case .surprised: lang.remarkToday(subs.filter { $0.due == today }.count)
        case .asleep: lang.remarkCalm
        }
    }
}

/// One month of the calendar: leading empty cells, then all its dates.
public struct MonthGrid: Equatable, Sendable {
    public let first: Day
    public let cells: [Day?]
    public let weekdaySymbols: [String]

    public init(containing day: Day, _ lang: Language) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = lang.locale
        let start = Day(day.year, day.month, 1)
        let count = start.days(until: start.adding(1, .month))
        let blanks = (start.weekday - calendar.firstWeekday + 7) % 7
        first = start
        cells = Array(repeating: nil, count: blanks) + (0..<count).map { start.adding($0, .day) }
        let symbols = calendar.shortStandaloneWeekdaySymbols
        weekdaySymbols = (0..<7).map { symbols[($0 + calendar.firstWeekday - 1) % 7] }
    }
}

public struct StatusColumn: Equatable, Sendable {
    public let value: String
    public let label: String

    public init(value: String, label: String) {
        self.value = value
        self.label = label
    }

    /// The two-line text in the menu bar. Empty means show only the mascot.
    public static func columns(for subs: [Subscription], today: Day, text: Preferences.MenuBarText = .full,
                               _ lang: Language) -> [StatusColumn] {
        guard !subs.isEmpty, text != .none else { return [] }
        var result: [StatusColumn] = []
        let overdue = subs.filter { $0.due < today }.count
        if overdue > 0 { result.append(.init(value: "\(overdue)", label: lang.late)) }
        let day = text == .tomorrow ? today.adding(1, .day) : today
        result.append(.init(value: "\(subs.filter { $0.due == day }.count)", label: text == .tomorrow ? lang.tomorrow : lang.today))
        if text == .full,
           let next = subs.filter({ $0.due > today }).min(by: { ($0.due, $0.name) < ($1.due, $1.name) }) {
            let n = today.days(until: next.due)
            let name = next.name.count > 12 ? next.name.prefix(11).trimmingCharacters(in: .whitespaces) + "…" : next.name
            result.append(.init(value: n == 1 ? lang.tomorrow : lang.duration(n, .day), label: name))
        }
        return result
    }
}
