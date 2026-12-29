/// One unpaid due date of a subscription, as shown on the calendar.
public struct Bill: Identifiable, Hashable, Sendable {
    public let subscription: Subscription
    public let day: Day

    public var id: String { "\(subscription.id.uuidString)|\(day)" }

    /// All unpaid bills in the month that contains `day`, soonest first.
    public static func inMonth(of day: Day, _ subs: [Subscription]) -> [Bill] {
        subs.flatMap { sub in sub.unpaidDues(inMonthOf: day).map { Bill(subscription: sub, day: $0) } }
            .sorted { ($0.day, $0.subscription.name, $0.id) < ($1.day, $1.subscription.name, $1.id) }
    }
}

extension Subscription {
    /// Paid periods are left out, because past prices are not stored.
    func unpaidDues(inMonthOf day: Day) -> [Day] {
        let start = Day(day.year, day.month, 1), end = start.adding(1, .month)
        switch cycle.unit {
        case .month, .year:
            // A due date never leaves its month (31 Jan → 28 Feb), so counting months is enough.
            let step = cycle.count * (cycle.unit == .year ? 12 : 1)
            let months = (start.year - anchor.year) * 12 + start.month - anchor.month
            guard months >= 0, months % step == 0, months / step >= paidPeriods else { return [] }
            return [anchor.adding(months, .month)]
        case .day, .week:
            let step = cycle.count * (cycle.unit == .week ? 7 : 1)
            let wait = anchor.days(until: start)
            let first = max(paidPeriods, wait > 0 ? (wait + step - 1) / step : 0)
            return Array(sequence(first: anchor.adding(first * step, .day)) { $0.adding(step, .day) }.prefix { $0 < end })
        }
    }
}
