import SubscriptionCore
import SwiftUI

/// Calendar page: a month with every bill on its date, next to the month's total and list.
struct CalendarView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    /// Nil follows the current month, also after midnight.
    @ViewState private var month: Day?
    @ViewState private var selected: Day?
    @ViewState private var forward = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    init(state: AppState, store: SubscriptionStore, month: Day? = nil, selected: Day? = nil) {
        self.state = state
        self.store = store
        _month = ViewState(initialValue: month)
        _selected = ViewState(initialValue: selected)
    }

    var body: some View {
        let shown = month ?? store.today
        let bills = Bill.inMonth(of: shown, store.subscriptions)
        VStack(spacing: 14) {
            HStack(spacing: 10) {
                Text(lang.calendar).font(.bonbil(24, .bold)).lineLimit(1)
                Spacer()
                Button { state.editing = .init(subscription: nil) } label: { Label(lang.add, systemImage: "plus") }
                    .buttonStyle(.pill(.filled)).keyboardShortcut("n")
            }
            HStack(alignment: .top, spacing: 20) {
                GeometryReader { space in monthCard(shown, bills, space.size).enter(.rise) }
                summary(shown, bills).frame(width: 214)
            }
            .frame(maxHeight: .infinity)
        }
        .padding(.horizontal, 22).padding(.top, 24).padding(.bottom, 20)
    }

    // MARK: Month

    /// Always six weeks, so the card keeps its size from month to month.
    private func monthCard(_ shown: Day, _ bills: [Bill], _ space: CGSize) -> some View {
        let grid = MonthGrid(containing: shown, lang)
        let byDay = Dictionary(grouping: bills, by: \.day)
        let order = Dictionary(uniqueKeysWithValues: byDay.keys.sorted().enumerated().map { ($1, $0) })
        let blanks = grid.cells.prefix { $0 == nil }.count
        let width = max(0, (space.width - 32) / 7), height = max(0, min(width * 1.3, (space.height - 32 - 72) / 6))
        let tile = min(width * 0.7, height * 0.6, 60)
        return VStack(spacing: 8) {
            HStack(spacing: 6) {
                Text(Wording.month(grid.first, lang)).font(.bonbil(19, .bold)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 4)
                if !isSameMonth(shown, store.today) {
                    Button(lang.today) { show(nil) }.buttonStyle(.pill(.soft, .small)).fixedSize()
                }
                let atStart = isSameMonth(shown, earliest)
                IconButton(icon: "chevron.left", label: lang.previousMonth, diameter: 28) { show(grid.first.adding(-1, .month)) }
                    .disabled(atStart).opacity(atStart ? 0.35 : 1)
                IconButton(icon: "chevron.right", label: lang.nextMonth, diameter: 28) { show(grid.first.adding(1, .month)) }
            }
            .frame(height: 30)
            HStack(spacing: 0) {
                ForEach(Array(grid.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(.bonbil(11, .semibold)).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                }
            }
            .frame(height: 26, alignment: .bottom)
            ZStack {
                VStack(spacing: 0) {
                    ForEach(0..<6, id: \.self) { week in
                        HStack(spacing: 0) {
                            ForEach(0..<7, id: \.self) { weekday in
                                let day = grid.first.adding(week * 7 + weekday - blanks, .day)
                                Group {
                                    if isSameMonth(day, grid.first) {
                                        if let rank = order[day] {
                                            cell(day, byDay[day] ?? [], tile).enter(.pop, rank + 2)
                                        } else {
                                            cell(day, [], tile)
                                        }
                                    } else {
                                        Text("\(day.day)").font(.bonbil(numberSize(tile))).foregroundStyle(.primary.opacity(0.22)).accessibilityHidden(true)
                                    }
                                }
                                .frame(maxWidth: .infinity).frame(height: height)
                            }
                        }
                    }
                }
                // A new month comes in from the side it was asked for.
                .id(grid.first)
                .transition(.asymmetric(insertion: .offset(x: reduceMotion ? 0 : forward ? 34 : -34).combined(with: .opacity), removal: .opacity))
            }
        }
        .card(padding: 16, radius: 22)
    }

    private func numberSize(_ tile: CGFloat) -> CGFloat { min(18, max(13, tile * 0.4)) }

    @ViewBuilder private func cell(_ day: Day, _ bills: [Bill], _ tile: CGFloat) -> some View {
        let isToday = day == store.today
        if bills.isEmpty {
            Text("\(day.day)")
                .font(.bonbil(numberSize(tile), isToday ? .bold : .medium))
                .foregroundStyle(isToday ? color.accent : day < store.today ? .secondary : .primary)
                .frame(width: max(26, tile), height: max(26, tile))
                .overlay(Circle().strokeBorder(color.accent.opacity(isToday ? 0.6 : 0), lineWidth: 1.5))
                .accessibilityLabel(Wording.longDate(day, lang))
        } else {
            DayTile(day: day, bills: bills, today: store.today, size: tile, dimmed: selected != nil && selected != day) {
                withAnimation(.easeOut(duration: 0.15)) { selected = selected == day ? nil : day }
            }
            .accessibilityAddTraits(selected == day ? .isSelected : [])
        }
    }

    // MARK: Total and list

    private func summary(_ shown: Day, _ bills: [Bill]) -> some View {
        let listed = selected.map { day in bills.filter { $0.day == day } } ?? bills
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(lang.dueIn(month: Wording.monthName(shown, lang))).font(.bonbil(13, .semibold)).opacity(0.8)
                Text(bills.isEmpty ? "–" : Money.total(bills.map(\.subscription)))
                    .font(.bonbil(25, .bold)).lineLimit(2).minimumScaleFactor(0.6)
                    .contentTransition(.numericText())
                Text(lang.bills(bills.count)).font(.bonbil(12)).opacity(0.75)
            }
            .foregroundStyle(bills.isEmpty ? Color.primary : .white)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(bills.isEmpty ? AnyShapeStyle(Color.primary.opacity(0.055)) : AnyShapeStyle(color.accent.gradient)))
            .enter(.rise, 2)
            if bills.isEmpty {
                VStack(spacing: 10) {
                    let none = store.subscriptions.isEmpty
                    BonbilView(mood: none ? .happy : .asleep, size: 104)
                    Text(none ? lang.remarkEmpty : lang.noBillsThisMonth)
                        .font(.bonbil(13)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                if let selected {
                    HStack {
                        Text(Wording.shortDate(selected, lang)).font(.bonbil(13, .bold))
                        Spacer()
                        IconButton(icon: "xmark", label: lang.showWholeMonth, diameter: 22) {
                            withAnimation(.easeOut(duration: 0.15)) { self.selected = nil }
                        }
                    }
                    .padding(.horizontal, 4)
                }
                ScrollView {
                    VStack(spacing: 7) {
                        ForEach(Array(listed.enumerated()), id: \.element.id) { index, bill in
                            BillRow(bill: bill, today: store.today) { state.editing = .init(subscription: bill.subscription) }.enter(.slide, index + 3)
                        }
                    }
                    // Room for the card shadows, which the scroll view would cut off.
                    .padding(.horizontal, 10).padding(.vertical, 8)
                }
                .padding(.horizontal, -10).padding(.top, -8)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
        // The selected date can lose its bills, such as after a payment.
        .onChange(of: store.subscriptions) {
            if let day = selected, !Bill.inMonth(of: day, store.subscriptions).contains(where: { $0.day == day }) { selected = nil }
        }
    }

    /// Earlier months have nothing left to pay.
    private var earliest: Day { min(store.today, store.sorted.first?.due ?? store.today) }

    private func isSameMonth(_ a: Day, _ b: Day) -> Bool { a.year == b.year && a.month == b.month }

    private func show(_ day: Day?) {
        forward = (day ?? store.today) > (month ?? store.today)
        withAnimation(.easeOut(duration: 0.28)) {
            month = day.flatMap { isSameMonth($0, store.today) ? nil : $0 }
            selected = nil
        }
    }
}

/// The badges of one date's subscriptions, with the date in the corner.
private struct DayTile: View {
    let day: Day
    let bills: [Bill]
    let today: Day
    let size: CGFloat
    let dimmed: Bool
    let action: () -> Void
    @ViewState private var hovering = false
    @Environment(\.lang) private var lang
    @Environment(\.colorScheme) private var scheme
    @Environment(\.mascotColor) private var color

    var body: some View {
        Button(action: action) {
            ZStack {
                if bills.count > 1 {
                    Avatar(name: bills[1].subscription.name, size: size).rotationEffect(.degrees(9)).offset(x: size * 0.12, y: -size * 0.09).opacity(0.75)
                }
                Avatar(name: bills[0].subscription.name, size: size).rotationEffect(.degrees(-5))
                    .shadow(color: .black.opacity(0.15), radius: 3, y: 2)
            }
            .overlay(alignment: .topLeading) {
                if bills.count > 1 { mark("×\(bills.count)", 0.85, filled: nil).offset(x: -size * 0.24, y: -size * 0.22) }
            }
            .overlay(alignment: .bottomTrailing) {
                mark("\(day.day)", 1, filled: day < today ? .red : day == today ? color.accent : nil).offset(x: size * 0.24, y: size * 0.22)
            }
            .scaleEffect(hovering ? 1.08 : 1)
            .opacity(dimmed ? 0.35 : 1)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.spring(duration: 0.2), value: hovering)
        .help(names)
        .accessibilityLabel("\(Wording.longDate(day, lang)): \(names)")
    }

    private var names: String {
        bills.map { "\($0.subscription.fullName) \(Money.format($0.subscription.amount, $0.subscription.currency))" }.joined(separator: ", ")
    }

    private func mark(_ text: String, _ scale: CGFloat, filled: Color?) -> some View {
        let font = min(14, max(9.5, size * 0.31)) * scale
        return Text(text).font(.bonbil(font, .bold)).monospacedDigit().fixedSize()
            .foregroundStyle(filled == nil ? Color.primary : .white)
            .padding(.horizontal, font * 0.42).frame(minWidth: font * 1.65, minHeight: font * 1.6)
            .background(Capsule().fill(filled ?? (scheme == .dark ? Color(white: 0.26) : .white)))
            .overlay(Capsule().strokeBorder(Color.primary.opacity(filled == nil ? 0.12 : 0)))
    }
}

/// Compact row for one bill on the calendar page.
private struct BillRow: View {
    let bill: Bill
    let today: Day
    let edit: () -> Void
    @Environment(\.lang) private var lang

    var body: some View {
        let sub = bill.subscription
        Button(action: edit) {
            HStack(spacing: 9) {
                Avatar(name: sub.name, size: 30)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(sub.name).font(.bonbil(13, .semibold)).lineLimit(1)
                        Spacer(minLength: 0)
                        Text(Money.format(sub.amount, sub.currency)).font(.bonbil(12.5, .semibold)).lineLimit(1).fixedSize()
                    }
                    HStack(spacing: 6) {
                        Text(Wording.shortDate(bill.day, lang)).font(.bonbil(11))
                            .foregroundStyle(bill.day < today ? Color.red : .secondary).lineLimit(1).layoutPriority(1)
                        if let group = sub.group { GroupTag(name: group) }
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain).help(lang.edit)
        .card(padding: 10, radius: 14)
    }
}
