import Foundation
import Testing
@testable import SubscriptionCore

private typealias Subscription = SubscriptionCore.Subscription
private let jakarta = TimeZone(identifier: "Asia/Jakarta")!

private func sub(_ name: String = "VPS", _ amount: Decimal = 100, _ currency: SubscriptionCore.Currency = .usd,
                 _ cycle: Cycle = Cycle(1, .month), due: Day, url: String? = nil) -> Subscription {
    Subscription(name: name, amount: amount, currency: currency, cycle: cycle, due: due, payURL: url)
}

private func prefs(_ change: (inout Preferences) -> Void = { _ in }) -> Preferences {
    var p = Preferences()
    p.language = .id
    change(&p)
    return p
}

private func tempDir() -> URL {
    FileManager.default.temporaryDirectory.appendingPathComponent("bonbil-\(UUID().uuidString)")
}

@MainActor @Suite struct GroupTests {
    private let today = Day(2026, 12, 29)

    private func vps(_ group: String?, _ amount: Decimal = 100, due: Day = Day(2026, 12, 30)) -> Subscription {
        var s = sub("VPS", amount, due: due)
        s.group = group
        return s
    }

    /// Other people can see the menu bar and notifications, so a project name must never appear there.
    @Test func staysInsideTheApp() {
        for language in Language.allCases {
            for due in [today, today.adding(1, .day), today.adding(16, .day), today.adding(-2, .day)] {
                let secret = vps("Gembil", due: due)
                let columns = StatusColumn.columns(for: [secret], today: today, language)
                let reminders = Reminder.plan(for: [secret], now: today.date(hour: 1).addingTimeInterval(-40 * 86400), preferences: prefs { $0.language = language })
                #expect(!reminders.isEmpty && reminders.allSatisfy { $0.title.contains("VPS") })
                let shown = columns.flatMap { [$0.value, $0.label] } + reminders.flatMap { [$0.title, $0.body, $0.id] }
                    + [Wording.headline([secret], today: today, language)]
                #expect(!shown.contains { $0.contains("Gembil") })
            }
        }
        #expect(StatusColumn.columns(for: [vps("Gembil", due: today.adding(16, .day))], today: today, .id).last == .init(value: "16 hari", label: "VPS"))
    }

    @Test func readsFilesFromBeforeGroups() throws {
        let old = """
        [{"id":"6F1B7F2C-0B0E-4B52-9B5E-0C7A3C5B1D11","name":"VPS - Bonbil","amount":12.99,"currency":"USD",
          "cycle":{"count":1,"unit":"month"},"anchor":"2027-01-14","paidPeriods":0}]
        """
        let item = try #require(try SubscriptionStore.decode(Data(old.utf8)).first)
        #expect(item.group == nil && item.fullName == "VPS - Bonbil")
        // Without a group, the file looks the same as before.
        #expect(!String(decoding: try JSONEncoder().encode([item]), as: UTF8.self).contains("group"))
        let grouped = try JSONEncoder().encode([vps("Bonbil")])
        #expect(try SubscriptionStore.decode(grouped).first?.group == "Bonbil")
    }

    @Test func cleansUpTypedNames() {
        let used = Subscription.groups(in: [vps("Office"), vps("Bonbil"), vps(nil), vps("Bonbil")])
        #expect(used == ["Bonbil", "Office"])
        #expect(Subscription.group(from: "  bonbil ", existing: used) == "Bonbil")
        #expect(Subscription.group(from: "Gembil", existing: used) == "Gembil")
        #expect(Subscription.group(from: " \n ", existing: used) == nil)
        #expect(Subscription.group(from: String(repeating: "a", count: 90), existing: [])?.count == 30)
        #expect(vps("Bonbil").fullName == "VPS (Bonbil)" && vps(nil).fullName == "VPS")
    }

    @Test func addsUpEachGroup() {
        let yearly = { var s = sub("Domain", 120, .usd, Cycle(1, .year), due: Day(2027, 3, 1)); s.group = "Bonbil"; return s }()
        let rupiah = { var s = sub("VPS", 150_000, .idr, due: Day(2027, 1, 1)); s.group = "Bonbil"; return s }()
        let all = [vps(nil, 900), vps("Bonbil", 10), vps("Office", 50), yearly, rupiah]
        let groups = Spending.groups(all, in: .usd)
        #expect(groups.map(\.name) == ["Office", "Bonbil", nil])
        #expect(groups.map { $0.average(per: .month) } == [50, 20, 900])
        #expect(groups.map(\.subscriptions.count) == [1, 2, 1])
        // Nothing is counted twice or lost.
        #expect(groups.reduce(0) { $0 + $1.average(per: .year) } == Spending.ranking(all, in: .usd).reduce(0) { $0 + $1.average(per: .year) })
        #expect(Spending.groups(all, in: .idr).map(\.name) == ["Bonbil"])
    }
}

@Suite struct ScheduleTests {
    @Test func monthEndReturnsTo31() {
        var s = sub(due: Day(2027, 1, 31))
        var dues: [Day] = []
        for _ in 0..<3 { s.markPaid(); dues.append(s.due) }
        #expect(dues == [Day(2027, 2, 28), Day(2027, 3, 31), Day(2027, 4, 30)])
    }

    @Test func leapDayAndMultiYear() {
        var yearly = sub("d", 1, .usd, Cycle(1, .year), due: Day(2028, 2, 29))
        yearly.markPaid()
        #expect(yearly.due == Day(2029, 2, 28))
        for _ in 0..<3 { yearly.markPaid() }
        #expect(yearly.due == Day(2032, 2, 29))
        var domain = sub("d", 1, .usd, Cycle(3, .year), due: Day(2026, 12, 29))
        domain.markPaid()
        #expect(domain.due == Day(2029, 12, 29))
    }

    @Test func weekAndDayCycles() {
        var w = sub("w", 1, .usd, Cycle(2, .week), due: Day(2026, 12, 29)); w.markPaid()
        #expect(w.due == Day(2027, 1, 12))
        var d = sub("d", 1, .usd, Cycle(90, .day), due: Day(2026, 12, 29)); d.markPaid()
        #expect(d.due == Day(2027, 3, 29))
    }

    @Test func editingWithoutScheduleChangeKeepsAnchor() {
        var s = sub(due: Day(2027, 1, 31)); s.markPaid()
        s.reschedule(due: s.due, cycle: s.cycle)
        s.markPaid()
        #expect(s.due == Day(2027, 3, 31))
        s.reschedule(due: Day(2027, 4, 5), cycle: s.cycle)
        #expect(s.due == Day(2027, 4, 5))
        s.markPaid()
        #expect(s.due == Day(2027, 5, 5))
    }

    @Test func sectionsBoundaries() {
        let t = Day(2026, 12, 29)
        #expect(Section(due: Day(2026, 12, 28), today: t) == .overdue)
        #expect(Section(due: t, today: t) == .today)
        #expect(Section(due: Day(2027, 1, 5), today: t) == .week)
        #expect(Section(due: Day(2027, 1, 6), today: t) == .later)
    }

    @Test func dayUsesLocalTimeZone() {
        // 28 Dec 18:00 UTC is already 29 Dec in Jakarta.
        let date = Day(2026, 12, 28).date(hour: 18, timeZone: TimeZone(secondsFromGMT: 0)!)
        #expect(Day(date, timeZone: jakarta) == Day(2026, 12, 29))
    }
}

@Suite struct BillTests {
    private func days(_ sub: Subscription, _ year: Int, _ month: Int) -> [Int] {
        Bill.inMonth(of: Day(year, month, 15), [sub]).map(\.day.day)
    }

    @Test func monthlyClampsToMonthEnd() {
        let rent = sub(due: Day(2026, 12, 31))
        #expect(days(rent, 2026, 11) == [] && days(rent, 2026, 12) == [31] && days(rent, 2027, 2) == [28] && days(rent, 2027, 3) == [31])
    }

    @Test func longCyclesSkipMonths() {
        let quarterly = sub("A", 1, .usd, Cycle(3, .month), due: Day(2026, 11, 5))
        #expect((1...12).filter { !days(quarterly, 2027, $0).isEmpty } == [2, 5, 8, 11])
        let yearly = sub("B", 1, .usd, Cycle(1, .year), due: Day(2028, 2, 29))
        #expect(days(yearly, 2028, 2) == [29] && days(yearly, 2029, 2) == [28] && days(yearly, 2032, 2) == [29] && days(yearly, 2029, 3) == [])
    }

    @Test func weeklyAndDailyRepeatWithinTheMonth() {
        let weekly = sub("A", 1, .usd, Cycle(1, .week), due: Day(2026, 12, 29))
        #expect(days(weekly, 2026, 12) == [29] && days(weekly, 2027, 1) == [5, 12, 19, 26] && days(weekly, 2027, 2) == [2, 9, 16, 23])
        let tenDays = sub("B", 1, .usd, Cycle(10, .day), due: Day(2026, 12, 29))
        #expect(days(tenDays, 2027, 1) == [8, 18, 28] && days(sub("C", 1, .usd, Cycle(1, .day), due: Day(2026, 12, 29)), 2027, 1) == Array(1...31))
    }

    /// The calendar must agree with the due dates used everywhere else in the app.
    @Test(arguments: [Cycle(1, .month), Cycle(3, .month), Cycle(1, .year), Cycle(2, .week), Cycle(45, .day)])
    func matchesDueDatesAndSkipsPaidOnes(cycle: Cycle) {
        var item = sub("A", 1, .usd, cycle, due: Day(2026, 1, 31))
        for _ in 0..<30 {
            let due = item.due
            #expect(Bill.inMonth(of: due, [item]).first?.day == due)
            item.markPaid()
            #expect(!Bill.inMonth(of: due, [item]).contains { $0.day <= due })
        }
    }

    @Test func sortsByDayThenName() {
        let bills = Bill.inMonth(of: Day(2027, 1, 1), [sub("B", due: Day(2027, 1, 9)), sub("C", due: Day(2027, 1, 2)), sub("A", due: Day(2027, 1, 9))])
        #expect(bills.map(\.subscription.name) == ["C", "A", "B"] && Set(bills.map(\.id)).count == 3)
    }
}

@Suite struct SpendingTests {
    private let today = Day(2026, 12, 29)

    @Test func spreadsEveryCycleOverTime() {
        let cost = { (cycle: Cycle, period: Spending.Period) in sub("A", 120, .usd, cycle, due: Day(2027, 1, 1)).average(per: period) }
        #expect(cost(Cycle(1, .month), .month) == 120 && cost(Cycle(1, .month), .year) == 1440)
        #expect(cost(Cycle(1, .year), .month) == 10 && cost(Cycle(1, .year), .year) == 120)
        #expect(cost(Cycle(3, .month), .month) == 40 && cost(Cycle(2, .year), .year) == 60)
        #expect(cost(Cycle(1, .day), .year) == 43800 && cost(Cycle(7, .day), .year) == cost(Cycle(1, .week), .year))
    }

    @Test func keepsCurrenciesApartAndRounds() {
        let subs = [sub("A", 100, .idr, Cycle(3, .month), due: today), sub("B", 10, .usd, Cycle(1, .week), due: today), sub("C", 100, .jpy, Cycle(1, .year), due: today)]
        #expect(Spending.currencies(subs) == [.idr, .usd, .jpy])
        #expect(Spending.total(subs, per: .month) == "Rp 33 + $43.45 + ¥8")
        #expect(Spending.total([], per: .month).isEmpty)
    }

    /// A large yearly bill can be cheaper than a small monthly one.
    @Test func ranksByAverage() {
        let subs = [sub("Yearly", 100, .usd, Cycle(1, .year), due: today), sub("Monthly", 20, .usd, Cycle(1, .month), due: today),
                    sub("Also monthly", 20, .usd, Cycle(1, .month), due: today), sub("Other", 1, .idr, Cycle(1, .day), due: today)]
        #expect(Spending.ranking(subs, in: .usd).map(\.name) == ["Also monthly", "Monthly", "Yearly"])
    }

    @Test func showsTheNextSixMonths() throws {
        let subs = [sub("Music", 10, .usd, Cycle(1, .month), due: today), sub("Design", 90, .usd, Cycle(1, .year), due: Day(2027, 3, 14)),
                    sub("Internet", 5000, .idr, Cycle(1, .month), due: today)]
        let months = Spending.nextMonths(after: today, subs, in: .usd)
        #expect(months.map(\.first) == [1, 2, 3, 4, 5, 6].map { Day(2027, $0, 1) })
        #expect(months.map(\.amount) == [10, 10, 100, 10, 10, 10])
        let peak = try #require(Spending.peak(of: months, subs, in: .usd))
        #expect(peak.month == Day(2027, 3, 1) && peak.cause.name == "Design")
        #expect(Spending.peak(of: Spending.nextMonths(after: today, subs, in: .idr), subs, in: .idr) == nil)
    }

    /// The list behind a bar must add up to that bar.
    @Test func listsWhatMakesUpAMonth() {
        let subs = [sub("Music", 10, .usd, Cycle(1, .month), due: today), sub("Gym", 9, .usd, Cycle(1, .week), due: today),
                    sub("Design", 90, .usd, Cycle(1, .year), due: Day(2027, 3, 14)), sub("Internet", 5000, .idr, Cycle(1, .month), due: today)]
        let january = Spending.items(inMonthOf: Day(2027, 1, 1), subs, in: .usd)
        #expect(january.map(\.subscription.name) == ["Gym", "Music"] && january[0].days.map(\.day) == [5, 12, 19, 26] && january[0].amount == 36)
        for month in Spending.nextMonths(after: today, subs, in: .usd) {
            #expect(Spending.items(inMonthOf: month.first, subs, in: .usd).reduce(0) { $0 + $1.amount } == month.amount)
        }
    }

    @Test func shortAmounts() {
        #expect(Money.short(630_000, .idr, .id) == "Rp 630\u{a0}rb" && Money.short(630_000, .krw, .ko) == "₩63만")
        #expect(Money.short(Decimal(string: "41.5")!, .usd, .en) == "$41.50" && Money.short(1_830_000, .idr, .en) == "Rp 1.83m")
    }
}

@Suite struct TextTests {
    @Test(arguments: [("350000", "350000"), ("350.000", "350000"), ("Rp 1.250.000", "1250000"), ("12.50", "12.5"),
                      ("12,5", "12.5"), ("$1,200.50", "1200.5"), ("1.200,50", "1200.5"), ("0", "0")])
    func parses(input: String, expected: String) {
        #expect(Money.parse(input) == Decimal(string: expected))
    }

    @Test(arguments: ["", "abc", "-5", "12x", ".", "5."])
    func rejects(input: String) { #expect(Money.parse(input) == nil) }

    @Test func formats() {
        #expect(Money.format(350000, .idr) == "Rp 350.000")
        #expect(Money.format(Decimal(string: "12.5")!, .usd) == "$12.50")
        let d = Day(2026, 12, 29)
        #expect(Money.total([sub("a", 350000, .idr, due: d), sub("b", 12, due: d), sub("c", 3, due: d)]) == "Rp 350.000 + $15")
    }

    @Test func fullWidthDigits() {
        #expect(Money.parse("１，４８０", .jpy) == 1480 && Money.parse("￥１４８０", .jpy) == 1480)
        #expect(Money.parse("１２．５０", .cny) == Decimal(string: "12.5"))
    }

    @Test func otherCurrencies() {
        #expect(Money.format(14900, .krw) == "₩14,900" && Money.format(1480, .jpy) == "¥1,480")
        #expect(Money.format(Decimal(string: "25.5")!, .cny) == "CN¥25.50")
        #expect(Money.parse("₩14,900", .krw) == 14900 && Money.parse("1,480円", .jpy) == 1480 && Money.parse("CN¥25.50", .cny) == Decimal(string: "25.5"))
        // Yen and won have no decimals.
        #expect(Money.parse("12.50", .jpy) == nil && Money.parse("12.50", .krw) == nil && Money.parse("12.50", .cny) != nil)
        for currency in Currency.allCases {
            #expect(Money.parse(currency.example, currency) != nil && Currency.choices.contains(currency))
        }
        #expect(Currency.regional("IDR") == .idr && Currency.regional("JPY") == .jpy)
        #expect(Currency.regional("EUR") == .usd && Currency.regional(nil) == .usd)
    }

    @Test func links() {
        #expect(Subscription.normalizedURL("panel.example.com/billing")?.absoluteString == "https://panel.example.com/billing")
        #expect(Subscription.normalizedURL("http://localhost:3000") != nil)
        for bad in ["", "file:///etc/passwd", "javascript:alert(1)", "hello", "ssh://a.com"] {
            #expect(Subscription.normalizedURL(bad) == nil)
        }
    }

    @Test func statusColumns() {
        let t = Day(2026, 12, 29)
        #expect(StatusColumn.columns(for: [], today: t, .id).isEmpty)
        let all = [sub("Old", due: Day(2026, 12, 20)), sub("A", due: t), sub("B", due: t), sub("Hetzner", due: Day(2027, 1, 1))]
        #expect(StatusColumn.columns(for: all, today: t, .id) == [
            .init(value: "1", label: "Telat"), .init(value: "2", label: "Hari ini"), .init(value: "3 hari", label: "Hetzner")])
        #expect(StatusColumn.columns(for: [sub("Domain renewal", due: Day(2026, 12, 30))], today: t, .id) == [
            .init(value: "0", label: "Hari ini"), .init(value: "Besok", label: "Domain rene…")])
        #expect(StatusColumn.columns(for: all, today: t, text: .today, .en) == [
            .init(value: "1", label: "Late"), .init(value: "2", label: "Today")])
        #expect(StatusColumn.columns(for: all, today: t, text: .none, .en).isEmpty)
        // Tomorrow takes the place of today. Late bills still show.
        let soon = all + [sub("C", due: Day(2026, 12, 30)), sub("D", due: Day(2026, 12, 30))]
        #expect(StatusColumn.columns(for: soon, today: t, text: .tomorrow, .en) == [
            .init(value: "1", label: "Late"), .init(value: "2", label: "Tomorrow")])
        #expect(StatusColumn.columns(for: [sub(due: Day(2027, 1, 15))], today: Day(2026, 12, 31), text: .tomorrow, .id) == [
            .init(value: "0", label: "Besok")])
        #expect(StatusColumn.columns(for: [sub(due: Day(2027, 1, 1))], today: Day(2026, 12, 31), text: .tomorrow, .en) == [
            .init(value: "1", label: "Tomorrow")])
    }
}

@Suite struct MoodTests {
    @Test func followsMostUrgentBill() {
        let t = Day(2026, 12, 29)
        let late = sub(due: Day(2026, 12, 28)), now = sub(due: t), later = sub(due: Day(2027, 1, 5))
        #expect(Mood(subscriptions: [], today: t) == .happy)
        #expect(Mood(subscriptions: [later], today: t) == .asleep)
        #expect(Mood(subscriptions: [later, now], today: t) == .surprised)
        #expect(Mood(subscriptions: [later, now, late], today: t) == .grumpy)
    }
}

@Suite struct ReminderTests {
    @Test func plansFutureOffsetsOnly() {
        let now = Day(2026, 12, 29).date(hour: 10, timeZone: jakarta)
        let s = sub("Hetzner", 350000, .idr, due: Day(2027, 1, 1))
        let plan = Reminder.plan(for: [s], now: now, preferences: prefs(), timeZone: jakarta)
        // 7 days before has passed, and so has 3 days before at 09:00 today.
        #expect(plan.map(\.fireDay) == [Day(2026, 12, 31), Day(2027, 1, 1)])
        #expect(plan.map(\.title) == ["Besok bayar Hetzner", "Hari ini bayar Hetzner"])
        #expect(plan[0].body == "Rp 350.000 · 1 Jan 2027")
    }

    @Test func followsPreferences() {
        let now = Day(2026, 12, 29).date(timeZone: jakarta)
        let s = sub("Hetzner", 12, due: Day(2027, 1, 20))
        let custom = Reminder.plan(for: [s], now: now, preferences: prefs { $0.language = .en; $0.reminderOffsets = [14, 0]; $0.reminderHour = 20 }, timeZone: jakarta)
        #expect(custom.map(\.fireDay) == [Day(2027, 1, 6), Day(2027, 1, 20)])
        #expect(custom.map(\.title) == ["Hetzner is due in 14 days", "Hetzner is due today"])
        #expect(custom.allSatisfy { $0.hour == 20 } && custom[0].body == "$12 · 20 Jan 2027")
        #expect(Reminder.plan(for: [s], now: now, preferences: prefs { $0.remindersEnabled = false }, timeZone: jakarta).isEmpty)
    }

    @Test func limitKeepsSoonest() {
        let now = Day(2026, 12, 29).date(timeZone: jakarta)
        let subs = (0..<40).map { sub("s\($0)", due: Day(2027, 1, 10).adding($0, .day)) }
        let plan = Reminder.plan(for: subs, now: now, preferences: prefs(), timeZone: jakarta)
        #expect(plan.count == Reminder.limit)
        #expect(plan.first?.fireDay == Day(2027, 1, 3))
        #expect(zip(plan, plan.dropFirst()).allSatisfy { $0.fireDay <= $1.fireDay })
    }
}

@MainActor @Suite struct StoreTests {
    @Test func roundTripAndUndo() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir, today: Day(2026, 12, 29))
        let s = sub("VPS", Decimal(string: "12.99")!, due: Day(2027, 1, 31), url: "a.com")
        store.save(s)
        store.markPaid(s.id, expectedDue: s.due)
        let reloaded = SubscriptionStore(directory: dir)
        #expect(reloaded.subscriptions == store.subscriptions)
        #expect(reloaded.subscriptions[0].amount == Decimal(string: "12.99"))
        #expect(reloaded.subscriptions[0].due == Day(2027, 2, 28))
        // An old notification must not mark the next period as paid.
        store.markPaid(s.id, expectedDue: s.due)
        #expect(store.subscriptions[0].paidPeriods == 1)
        store.undoLastPaid()
        #expect(store.subscriptions == [s])
        #expect(store.lastPaid == nil)
        store.delete(s.id)
        #expect(SubscriptionStore(directory: dir).subscriptions.isEmpty)
    }

    @Test func corruptFileIsBackedUp() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data("not json".utf8).write(to: dir.appendingPathComponent("subscriptions.json"))
        let store = SubscriptionStore(directory: dir)
        #expect(store.problem != nil)
        let backup = try #require(try FileManager.default.contentsOfDirectory(atPath: dir.path).first { $0.contains("damaged") })
        #expect(try String(contentsOf: dir.appendingPathComponent(backup), encoding: .utf8) == "not json")
    }
}

@MainActor @Suite struct BackupTests {
    @Test func restoreReplacesAndKeepsCopy() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir)
        var kept = sub("Old", due: Day(2027, 1, 31)); kept.markPaid()
        store.save(kept)
        let backup = try store.exportData()
        store.delete(kept.id)
        store.save(sub("New", due: Day(2027, 2, 1)))
        try store.restore(from: backup)
        #expect(store.subscriptions == [kept])
        #expect(SubscriptionStore(directory: dir).subscriptions == [kept])
        #expect(try FileManager.default.contentsOfDirectory(atPath: dir.path).contains { $0.contains("before-import") })
    }

    @Test func rejectsBadBackupsWithoutTouchingData() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let store = SubscriptionStore(directory: dir)
        let s = sub("Aman", due: Day(2027, 1, 1))
        store.save(s)
        let good = String(decoding: try store.exportData(), as: UTF8.self)
        let item = good.dropFirst().dropLast()
        let bad = ["{}", "hello", "[\(item),\(item)]",
                   good.replacingOccurrences(of: "\"count\" : 1", with: "\"count\" : 0"),
                   good.replacingOccurrences(of: "\"paidPeriods\" : 0", with: "\"paidPeriods\" : 99999999999"),
                   good.replacingOccurrences(of: "2027-01-01", with: "2027-02-31"),
                   good.replacingOccurrences(of: "2027-01-01", with: "9999999999999999-01-01"),
                   good.replacingOccurrences(of: "2027-01-01", with: "2027-99999999999999999-01"),
                   good.replacingOccurrences(of: "\"amount\" : 100", with: "\"amount\" : -1")]
        for text in bad {
            #expect(text != good)
            #expect(throws: StoreProblem.invalidBackup) { try store.restore(from: Data(text.utf8)) }
        }
        #expect(store.subscriptions == [s])
    }
}

@MainActor @Suite struct PreferencesTests {
    @Test func persistsAndToleratesUnknownValues() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let store = PreferencesStore(directory: dir)
        #expect(!store.value.isMenuBarActive)
        store.value.nickname = "Budi"
        store.value.onboardingDone = true
        store.value.toggleOffset(14)
        store.value.toggleOffset(3)
        #expect(store.value.reminderOffsets == [14, 7, 1, 0])
        #expect(PreferencesStore(directory: dir).value == store.value)
        try Data(#"{"nickname":"Ani","theme":"neon","reminderHour":99,"reminderOffsets":[7,500]}"#.utf8)
            .write(to: dir.appendingPathComponent("preferences.json"))
        let loaded = PreferencesStore(directory: dir).value
        #expect(loaded.nickname == "Ani" && loaded.theme == .system && loaded.reminderHour == 23 && loaded.reminderOffsets == [7])
    }

    @Test func newsIsShownOnceAfterAnUpdate() {
        var p = Preferences()
        #expect(!p.hasNews(in: "1.2.0"))
        p.onboardingDone = true
        #expect(p.hasNews(in: "1.2.0") && !p.hasNews(in: "0.0.0"))
        p.seenVersion = "1.2.0"
        #expect(!p.hasNews(in: "1.2.0") && p.hasNews(in: "1.3.0") && p.hasNews(in: "1.4.0") && p.hasNews(in: "1.4.1") && p.hasNews(in: "1.4.2") && p.hasNews(in: "1.4.3"))
    }

    /// Settings saved before updates existed must not turn them off.
    @Test func looksForUpdatesUnlessTurnedOff() throws {
        #expect(try JSONDecoder().decode(Preferences.self, from: Data("{}".utf8)).looksForUpdates)
        var off = Preferences()
        off.looksForUpdates = false
        #expect(try !JSONDecoder().decode(Preferences.self, from: JSONEncoder().encode(off)).looksForUpdates)
    }

    @Test(arguments: [("oranye", Preferences.MascotColor.orange), ("ungu", .purple), ("biru", .blue), ("pink", .pink), ("blue", .blue), ("neon", .orange)])
    func colorsSavedByVersion1StillLoad(saved: String, expected: Preferences.MascotColor) throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        try Data(#"{"mascotColor":"\#(saved)"}"#.utf8).write(to: dir.appendingPathComponent("preferences.json"))
        let store = PreferencesStore(directory: dir)
        #expect(store.value.mascotColor == expected)
        store.value.nickname = "Ani"
        #expect(PreferencesStore(directory: dir).value.mascotColor == expected)
    }

    @Test func startsInEnglish() {
        #expect(Preferences().language == .en)
    }

    /// Changing the currency in Settings must not touch saved prices.
    @Test func changingCurrencyKeepsSavedPrices() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let today = Day(2026, 12, 29)
        let preferences = PreferencesStore(directory: dir), store = SubscriptionStore(directory: dir, today: today)
        preferences.value.currency = .usd
        store.save(sub("VPS", Decimal(string: "12.5")!, .usd, due: today))
        let file = dir.appendingPathComponent("subscriptions.json"), before = try Data(contentsOf: file)
        for currency in Currency.allCases {
            preferences.value.currency = currency
            #expect(PreferencesStore(directory: dir).value.currency == currency)
            #expect(try Data(contentsOf: file) == before)
            #expect(Money.total(SubscriptionStore(directory: dir, today: today).subscriptions) == "$12.50")
        }
        store.save(sub("Spotify", 55000, .idr, due: today))
        store.save(sub("Course", 1480, .jpy, due: today))
        #expect(Money.total(SubscriptionStore(directory: dir, today: today).subscriptions) == "Rp 55.000 + $12.50 + ¥1,480")
        // Paying and undoing do not change it either.
        let vps = store.subscriptions[0]
        store.markPaid(vps.id, expectedDue: vps.due)
        #expect(store.subscriptions[0].currency == .usd && store.subscriptions[0].amount == Decimal(string: "12.5"))
    }

    @Test func languagesPersist() throws {
        let dir = tempDir(); defer { try? FileManager.default.removeItem(at: dir) }
        let store = PreferencesStore(directory: dir)
        for language in Language.allCases {
            store.value.language = language
            #expect(PreferencesStore(directory: dir).value.language == language)
        }
    }
}

@Suite struct LanguageTests {
    @Test func greetings() {
        #expect(Language.id.greeting(hour: 9, name: " Budi ") == "Pagi, Budi!")
        #expect(Language.id.greeting(hour: 2, name: "") == "Malam!")
        #expect(Language.en.greeting(hour: 11, name: "Ann") == "Good morning, Ann!")
        #expect(Language.en.greeting(hour: 13, name: "Ann") == "Good afternoon, Ann!")
        #expect(Language.ja.greeting(hour: 20, name: "Ann") == "こんばんは、Annさん！")
    }

    @Test func pluralsAndDates() {
        let d = Day(2026, 12, 30), t = Day(2026, 12, 29)
        #expect(Language.en.inDays(1) == "In 1 day" && Language.en.inDays(2) == "In 2 days")
        #expect(Wording.date(d, .en) == "30 Dec 2026" && Wording.date(d, .id) == "30 Des 2026")
        #expect(Wording.date(d, .ja) == "2026年12月30日" && Wording.date(d, .zhHans) == "2026年12月30日")
        #expect(Wording.date(d, .ko) == "2026년 12월 30일")
        #expect(Wording.relative(d, today: t, .ko) == "내일" && Wording.relative(t, today: t, .zhHans) == "今天")
        #expect(Wording.price(sub("d", 5, .usd, Cycle(3, .month), due: d), .ja) == "$5 / 3か月")
    }

    /// The calendar must place each date under its weekday, whatever the first day of the week is.
    @Test(arguments: Language.allCases)
    func monthGrid(lang: Language) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = lang.locale
        for (month, days) in [(Day(2026, 12, 29), 31), (Day(2027, 2, 1), 28), (Day(2028, 2, 29), 29), (Day(2027, 8, 31), 31)] {
            let grid = MonthGrid(containing: month, lang)
            let dates = grid.cells.compactMap { $0 }
            #expect(dates.count == days && dates.first == Day(month.year, month.month, 1) && dates.last?.day == days)
            #expect(grid.weekdaySymbols.count == 7 && Set(grid.weekdaySymbols).count == 7)
            for (index, cell) in grid.cells.enumerated() {
                guard let cell else { #expect(index < 7); continue }
                #expect(grid.weekdaySymbols[index % 7] == calendar.shortStandaloneWeekdaySymbols[cell.weekday - 1])
            }
        }
        #expect(Day(2026, 12, 29).weekday == 3) // Tuesday
    }
}
