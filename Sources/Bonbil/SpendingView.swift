import SubscriptionCore
import SwiftUI

/// What the subscriptions cost: the average, the most expensive ones and the coming months.
struct SpendingView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ViewState private var period: Spending.Period
    @ViewState private var chosen: SubscriptionCore.Currency?
    @ViewState private var showsAll = false
    /// The month in the chart whose subscriptions are listed.
    @ViewState private var opened: Day?
    @ViewState private var hovered: Day?
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    /// Longer lists start closed, so the coming months stay in sight.
    private static let listed = 5
    private static let content = "content"

    init(state: AppState, store: SubscriptionStore, preferences: PreferencesStore, period: Spending.Period = .month, currency: SubscriptionCore.Currency? = nil, opened: Day? = nil) {
        self.state = state
        self.store = store
        self.preferences = preferences
        _period = ViewState(initialValue: period)
        _chosen = ViewState(initialValue: currency)
        _opened = ViewState(initialValue: opened)
    }

    var body: some View {
        let currencies = Spending.currencies(store.subscriptions)
        VStack(spacing: 0) {
            HStack(spacing: 7) {
                Text(lang.spending).font(.bonbil(24, .bold)).lineLimit(1)
                Spacer()
                if !currencies.isEmpty {
                    ForEach(Spending.Period.allCases, id: \.self) { option in
                        Chip(title: lang.per(option), selected: period == option) { withAnimation(.easeOut(duration: 0.25)) { period = option } }
                    }
                }
            }
            .frame(height: 32)
            .padding(.horizontal, 22).padding(.top, 24).padding(.bottom, 8)
            if let first = currencies.first {
                // The chosen currency can disappear with its last subscription.
                let currency = [chosen, preferences.value.currency].compactMap { $0 }.first(where: currencies.contains) ?? first
                ScrollViewReader { scroll in ScrollView {
                    VStack(spacing: 14) {
                        total.enter(.rise)
                        if currencies.count > 1 {
                            HStack(spacing: 7) {
                                ForEach(currencies, id: \.self) { option in
                                    Chip(title: "\(option.symbol) \(option.rawValue)", selected: option == currency) {
                                        withAnimation(.easeOut(duration: 0.25)) { chosen = option; showsAll = false }
                                    }
                                }
                                Spacer(minLength: 0)
                            }
                            .enter(.rise, 1)
                        }
                        // Side by side in a wide window.
                        CardGrid(minimum: 440, spacing: 14) {
                            ranking(currency).enter(.rise, 2)
                            if store.subscriptions.contains(where: { $0.currency == currency && $0.group != nil }) {
                                groups(currency).enter(.rise, 3)
                            }
                            months(currency).enter(.rise, 3)
                        }
                    }
                    .padding(.horizontal, 22).padding(.top, 8).padding(.bottom, 22)
                    .id(Self.content)
                }
                // The list opens at the bottom of the page, so bring it into view.
                .onChange(of: opened) {
                    guard opened != nil else { return }
                    withAnimation(.easeOut(duration: 0.25)) { scroll.scrollTo(Self.content, anchor: .bottom) }
                } }
            } else {
                VStack(spacing: 12) {
                    BonbilView(mood: .happy, size: 140, alive: true)
                    Text(lang.remarkEmpty).font(.bonbil(15)).foregroundStyle(.secondary)
                    Button { state.editing = .init(subscription: nil) } label: { Label(lang.addFirst, systemImage: "plus") }
                        .buttonStyle(.pill(.filled, .large)).padding(.top, 4)
                }
                .enter(.rise)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private var total: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(lang.average(per: period)).font(.bonbil(13, .semibold)).opacity(0.8)
            Text(Spending.total(store.subscriptions, per: period)).font(.bonbil(27, .bold)).lineLimit(2).minimumScaleFactor(0.6)
                .contentTransition(.numericText())
            Text(lang.subscriptionCount(store.subscriptions.count)).font(.bonbil(12)).opacity(0.75)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(color.accent.gradient))
        .accessibilityElement(children: .combine)
    }

    // MARK: Most expensive

    private func ranking(_ currency: SubscriptionCore.Currency) -> some View {
        let all = Spending.ranking(store.subscriptions, in: currency)
        let top = all.first?.average(per: .year) ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(lang.mostExpensive).font(.bonbil(14, .bold))
                Spacer()
                if all.count > Self.listed {
                    Button(showsAll ? lang.showLess : lang.showAll(all.count)) { withAnimation(.easeOut(duration: 0.25)) { showsAll.toggle() } }
                        .buttonStyle(.pill(.soft, .small))
                }
            }
            .frame(height: 24)
            ForEach(showsAll ? all : Array(all.prefix(Self.listed))) { sub in
                Button { state.editing = .init(subscription: sub) } label: {
                    HStack(spacing: 11) {
                        Avatar(name: sub.name, size: 32)
                        VStack(alignment: .leading, spacing: 1) {
                            HStack(spacing: 5) {
                                Text(sub.name).font(.bonbil(13.5, .semibold)).lineLimit(1)
                                if let group = sub.group { GroupTag(name: group) }
                            }
                            Text(Wording.price(sub, lang)).font(.bonbil(11)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .frame(width: 150, alignment: .leading)
                        ShareBar(share: top > 0 ? share(sub.average(per: .year), of: top) : 0)
                        Text(Money.rounded(sub.average(per: period), currency)).font(.bonbil(13.5, .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                            .contentTransition(.numericText())
                            .frame(width: 104, alignment: .trailing)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain).help(lang.edit)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 16, radius: 20)
    }

    // MARK: Groups

    /// Shown only to people who use groups. A click lists the subscriptions of that group.
    private func groups(_ currency: SubscriptionCore.Currency) -> some View {
        let all = Spending.groups(store.subscriptions, in: currency)
        let top = all.map { $0.average(per: .year) }.max() ?? 0
        return VStack(alignment: .leading, spacing: 12) {
            Text(lang.perGroup).font(.bonbil(14, .bold)).frame(height: 24)
            ForEach(all) { group in
                Button { state.group = group.name; state.page = .subscriptions } label: {
                    HStack(spacing: 11) {
                        VStack(alignment: .leading, spacing: 1) {
                            Text(group.name ?? lang.noGroup).font(.bonbil(13.5, .semibold)).lineLimit(1)
                                .foregroundStyle(group.name == nil ? .secondary : .primary)
                            Text(lang.subscriptionCount(group.subscriptions.count)).font(.bonbil(11)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        .frame(width: 150, alignment: .leading)
                        ShareBar(share: share(group.average(per: .year), of: top))
                        Text(Money.rounded(group.average(per: period), currency)).font(.bonbil(13.5, .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                            .contentTransition(.numericText())
                            .frame(width: 104, alignment: .trailing)
                    }
                    .contentShape(Rectangle())
                }
                // Not disabled, because that would fade the numbers too.
                .buttonStyle(.plain).allowsHitTesting(group.name != nil)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 16, radius: 20)
    }

    // MARK: Coming months

    private func months(_ currency: SubscriptionCore.Currency) -> some View {
        let months = Spending.nextMonths(after: store.today, store.subscriptions, in: currency)
        let peak = Spending.peak(of: months, store.subscriptions, in: currency)
        let top = months.map(\.amount).max() ?? 0
        // An opened month can pass while the window stays open.
        let opened = months.first { $0.first == self.opened }
        return VStack(alignment: .leading, spacing: 3) {
            Text(lang.next6Months).font(.bonbil(14, .bold))
            if let peak {
                Text(lang.peak(month: Wording.monthName(peak.month, lang), cause: peak.cause.fullName)).font(.bonbil(12)).foregroundStyle(.secondary)
            } else if months.allSatisfy({ $0.amount == top }) {
                Text(lang.sameEveryMonth).font(.bonbil(12)).foregroundStyle(.secondary)
            }
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(Array(months.enumerated()), id: \.element.first) { index, month in
                    let isOpen = month.first == opened?.first
                    let strong = opened == nil ? month.first == peak?.month : isOpen
                    Button { withAnimation(.easeOut(duration: 0.25)) { self.opened = isOpen ? nil : month.first } } label: { VStack(spacing: 5) {
                        Text(Money.short(month.amount, currency, lang)).font(.bonbil(11.5, .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(color.accent.gradient).opacity(strong ? 1 : hovered == month.first ? 0.65 : 0.45)
                            .frame(maxWidth: 58).frame(height: max(6, 104 * share(month.amount, of: top)))
                            .enter(.grow, index + 3)
                        Text(Wording.shortMonth(month.first, lang)).font(.bonbil(11.5, isOpen ? .bold : .regular))
                            .foregroundStyle(isOpen ? .primary : .secondary).lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                    .contentShape(Rectangle()) }
                    .buttonStyle(.plain)
                    .onHover { hovered = $0 ? month.first : hovered == month.first ? nil : hovered }
                    .accessibilityAddTraits(isOpen ? .isSelected : [])
                    .accessibilityLabel("\(Wording.month(month.first, lang)): \(Money.rounded(month.amount, currency))")
                    .help("\(Wording.month(month.first, lang)): \(Money.rounded(month.amount, currency))")
                }
            }
            .frame(height: 146, alignment: .bottom)
            .padding(.top, 8)
            if let opened { details(of: opened, currency).padding(.top, 12).transition(.opacity) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: 16, radius: 20)
    }

    /// The subscriptions behind one bar of the chart.
    private func details(of month: Spending.Month, _ currency: SubscriptionCore.Currency) -> some View {
        let items = Spending.items(inMonthOf: month.first, store.subscriptions, in: currency)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Text(Wording.month(month.first, lang)).font(.bonbil(13, .bold))
                Text(Money.rounded(month.amount, currency)).font(.bonbil(13)).foregroundStyle(.secondary)
                Spacer()
                IconButton(icon: "xmark", label: lang.close, diameter: 22) { withAnimation(.easeOut(duration: 0.25)) { opened = nil } }
            }
            if items.isEmpty {
                Text(lang.noBillsThisMonth).font(.bonbil(12.5)).foregroundStyle(.secondary)
            }
            ForEach(items) { item in
                let sub = item.subscription
                Button { state.editing = .init(subscription: sub) } label: {
                    HStack(spacing: 10) {
                        Avatar(name: sub.name, size: 28)
                        Text(sub.name).font(.bonbil(13, .semibold)).lineLimit(1)
                        if let group = sub.group { GroupTag(name: group) }
                        Text(item.days.count == 1 ? Wording.shortDate(item.days[0], lang) : "\(item.days.count) × \(Money.format(sub.amount, currency))")
                            .font(.bonbil(12)).foregroundStyle(.secondary).lineLimit(1).fixedSize()
                        Spacer(minLength: 0)
                        Text(Money.format(item.amount, currency)).font(.bonbil(13, .semibold)).lineLimit(1).fixedSize()
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain).help(lang.edit)
            }
        }
        .padding(13)
        .background(RoundedRectangle(cornerRadius: 15, style: .continuous).fill(Color.primary.opacity(0.045)))
    }

    private func share(_ amount: Decimal, of top: Decimal) -> Double {
        top > 0 ? NSDecimalNumber(decimal: amount / top).doubleValue : 0
    }
}

/// How large one part is, compared with the largest.
private struct ShareBar: View {
    let share: Double
    @Environment(\.mascotColor) private var color

    var body: some View {
        GeometryReader { space in
            Capsule().fill(Color.primary.opacity(0.07))
                .overlay(alignment: .leading) {
                    Capsule().fill(color.accent.gradient).frame(width: max(space.size.height, space.size.width * share))
                }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}
