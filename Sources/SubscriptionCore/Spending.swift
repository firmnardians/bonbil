import Foundation

/// What subscriptions cost. Currencies are never mixed, because Bonbil does not look up exchange rates.
public enum Spending {
    public enum Period: CaseIterable, Sendable { case month, year }

    /// The bills of one calendar month.
    public struct Month: Equatable, Sendable {
        public let first: Day
        public let amount: Decimal
    }

    /// Everything one subscription costs in a month. A weekly one has several dates.
    public struct Item: Identifiable, Equatable, Sendable {
        public let subscription: Subscription
        public let days: [Day]
        public var id: UUID { subscription.id }
        public var amount: Decimal { subscription.amount * Decimal(days.count) }
    }

    /// Subscriptions that belong together. The name is empty for those without a group.
    public struct Group: Identifiable, Equatable, Sendable {
        public let name: String?
        public let subscriptions: [Subscription]
        public var id: String? { name }
        public func average(per period: Period) -> Decimal { subscriptions.reduce(0) { $0 + $1.average(per: period) } }
    }

    /// The currencies in use, in the order of `Money.total`.
    public static func currencies(_ subs: [Subscription]) -> [Currency] {
        Currency.allCases.filter { currency in subs.contains { $0.currency == currency } }
    }

    /// "Rp 730.000 + $24"
    public static func total(_ subs: [Subscription], per period: Period) -> String {
        currencies(subs).map { currency in
            Money.rounded(subs.filter { $0.currency == currency }.reduce(0) { $0 + $1.average(per: period) }, currency)
        }.joined(separator: " + ")
    }

    /// Most expensive first, compared by their average and not by the size of one bill.
    public static func ranking(_ subs: [Subscription], in currency: Currency) -> [Subscription] {
        subs.filter { $0.currency == currency }.sorted {
            let a = $0.average(per: .year), b = $1.average(per: .year)
            return a == b ? ($0.name, $0.id.uuidString) < ($1.name, $1.id.uuidString) : a > b
        }
    }

    /// What each group costs, the largest first. Subscriptions without a group come last.
    public static func groups(_ subs: [Subscription], in currency: Currency) -> [Group] {
        Dictionary(grouping: subs.filter { $0.currency == currency }, by: \.group)
            .map { Group(name: $0.key, subscriptions: $0.value) }
            .sorted {
                guard let a = $0.name, let b = $1.name else { return $0.name != nil }
                let x = $0.average(per: .year), y = $1.average(per: .year)
                return x == y ? a < b : x > y
            }
    }

    /// The bills of the coming months. The current month is left out, because its paid bills are no longer known.
    public static func nextMonths(_ count: Int = 6, after today: Day, _ subs: [Subscription], in currency: Currency) -> [Month] {
        let start = Day(today.year, today.month, 1), subs = subs.filter { $0.currency == currency }
        return (1...count).map { offset in
            let first = start.adding(offset, .month)
            return Month(first: first, amount: subs.reduce(0) { $0 + $1.cost(inMonthOf: first) })
        }
    }

    /// What makes up one month, the largest amount first.
    public static func items(inMonthOf day: Day, _ subs: [Subscription], in currency: Currency) -> [Item] {
        subs.filter { $0.currency == currency }.map { Item(subscription: $0, days: $0.unpaidDues(inMonthOf: day)) }
            .filter { !$0.days.isEmpty }
            .sorted { $0.amount == $1.amount ? ($0.subscription.name, $0.id.uuidString) < ($1.subscription.name, $1.id.uuidString) : $0.amount > $1.amount }
    }

    /// The month that costs more than every other one, and the subscription that causes it.
    public static func peak(of months: [Month], _ subs: [Subscription], in currency: Currency) -> (month: Day, cause: Subscription)? {
        guard months.count > 1, let top = months.max(by: { $0.amount < $1.amount }),
              months.filter({ $0.amount == top.amount }).count == 1 else { return nil }
        // How much more a subscription costs in that month than it usually does.
        let extra = { (sub: Subscription) in
            sub.cost(inMonthOf: top.first) * Decimal(months.count) - months.reduce(0) { $0 + sub.cost(inMonthOf: $1.first) }
        }
        return ranking(subs, in: currency).max { extra($0) < extra($1) }.map { (top.first, $0) }
    }
}

public extension Subscription {
    /// The cost spread evenly over time, so a yearly bill can be compared with a monthly one.
    func average(per period: Spending.Period) -> Decimal {
        let (times, years) = switch cycle.unit {
        case .day: (365, 1)
        case .week: (365, 7)
        case .month: (12, 1)
        case .year: (1, 1)
        }
        return amount * Decimal(times) / Decimal(years * cycle.count * (period == .month ? 12 : 1))
    }

    fileprivate func cost(inMonthOf day: Day) -> Decimal { amount * Decimal(unpaidDues(inMonthOf: day).count) }
}

public extension Money {
    /// For calculated amounts such as averages: cents only where people use them.
    static func rounded(_ amount: Decimal, _ currency: Currency) -> String {
        var source = amount, result = Decimal()
        NSDecimalRound(&result, &source, currency == .usd || currency == .cny ? 2 : 0, .plain)
        return format(result, currency)
    }

    /// Short text for charts: "Rp 1,8 jt", "₩63만". Small amounts are written in full.
    static func short(_ amount: Decimal, _ currency: Currency, _ lang: Language) -> String {
        guard amount >= 10_000 else { return rounded(amount, currency) }
        let number = amount.formatted(.number.notation(.compactName).precision(.significantDigits(1...3)).locale(lang.locale))
        return currency.symbol + (currency == .idr ? " " : "") + number
    }
}
