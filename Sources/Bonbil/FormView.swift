import SubscriptionCore
import SwiftUI

struct FormView: View {
    let original: Subscription?
    let today: Day
    /// Groups already in use, offered as a choice.
    let groups: [String]
    let save: (Subscription) -> Void
    let delete: (UUID) -> Void
    let cancel: () -> Void
    private let calendarOpen: Bool

    /// The most common cycles, so most people need only one click.
    private static let presets = [Cycle(1, .month), Cycle(3, .month), Cycle(1, .year)]

    @Environment(\.lang) private var lang
    @ViewState private var name: String
    @ViewState private var amount: String
    @ViewState private var currency: SubscriptionCore.Currency
    @ViewState private var cycle: Cycle
    @ViewState private var customCycle: Bool
    @ViewState private var due: Day
    @ViewState private var link: String
    @ViewState private var groupName: String
    @ViewState private var confirmingDelete = false

    init(original: Subscription?, template: SubscriptionTemplate? = nil, today: Day, currency: SubscriptionCore.Currency,
         groups: [String] = [], group: String? = nil, calendarOpen: Bool = false, save: @escaping (Subscription) -> Void,
         delete: @escaping (UUID) -> Void, cancel: @escaping () -> Void) {
        self.original = original
        self.today = today
        self.groups = groups
        self.save = save
        self.delete = delete
        self.cancel = cancel
        self.calendarOpen = calendarOpen
        let cycle = original?.cycle ?? template?.cycle ?? Cycle(1, .month)
        _name = ViewState(initialValue: original?.name ?? template?.name ?? "")
        _amount = ViewState(initialValue: original.map { "\($0.amount)" } ?? "")
        _currency = ViewState(initialValue: original?.currency ?? currency)
        _cycle = ViewState(initialValue: cycle)
        _customCycle = ViewState(initialValue: !Self.presets.contains(cycle))
        _due = ViewState(initialValue: original?.due ?? today)
        _link = ViewState(initialValue: original?.payURL ?? "")
        _groupName = ViewState(initialValue: original?.group ?? group ?? "")
    }

    private var parsedAmount: Decimal? { Money.parse(amount, currency) }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedLink: String { link.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var linkIsValid: Bool { trimmedLink.isEmpty || Subscription.normalizedURL(trimmedLink) != nil }
    private var chosenGroup: String? { Subscription.group(from: groupName, existing: groups) }
    private var isValid: Bool { !trimmedName.isEmpty && parsedAmount != nil && linkIsValid }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(original == nil ? lang.addSubscription : lang.editSubscription).font(.bonbil(19, .bold))
                Spacer()
                Button(action: cancel) {
                    Image(systemName: "xmark").font(.system(size: 12, weight: .bold)).foregroundStyle(.secondary)
                        .frame(width: 30, height: 30).background(Circle().fill(Color.primary.opacity(0.08)))
                }
                .buttonStyle(.plain).keyboardShortcut(.cancelAction).accessibilityLabel(lang.close).help(lang.close)
            }
            .padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 10)
            ScrollViewReader { scroll in ScrollView {
                VStack(alignment: .leading, spacing: 17) {
                    group(lang.name) { SoftField(label: lang.name, prompt: lang.nameHint, text: $name, large: true) }
                    group(lang.price) { price }
                    group(lang.repeats) { repeats }
                    group(lang.dueDate) {
                        DuePicker(day: $due, today: today, open: calendarOpen) { showCalendar(scroll) }
                    }
                    .id("due").onAppear { if calendarOpen { showCalendar(scroll) } }
                    group("\(lang.payLink) (\(lang.optional))") {
                        SoftField(label: lang.payLink, prompt: lang.linkHint, text: $link)
                        if !linkIsValid { hint(lang.linkError, isError: true) }
                    }
                    group("\(lang.group) (\(lang.optional))") {
                        SoftField(label: lang.group, prompt: lang.groupHint, text: $groupName)
                        if !groups.isEmpty {
                            FlowLayout {
                                ForEach(groups, id: \.self) { option in
                                    let isChosen = chosenGroup == option
                                    Chip(title: option, selected: isChosen) { groupName = isChosen ? "" : option }
                                }
                            }
                        }
                        hint(lang.groupHelp)
                    }
                }
                .padding(.horizontal, 18).padding(.vertical, 6)
            } }
            footer
        }
        .background(SoftBackground().ignoresSafeArea())
    }

    @ViewBuilder private var price: some View {
        HStack(spacing: 7) {
            CurrencyMenu(currency: $currency)
            SoftField(label: lang.price, prompt: currency.example, text: $amount, large: true)
        }
        if !amount.isEmpty {
            if let parsedAmount { hint(lang.savedAs(Money.format(parsedAmount, currency))) } else { hint(lang.priceError(currency.example), isError: true) }
        }
    }

    @ViewBuilder private var repeats: some View {
        FlowLayout {
            ForEach(Self.presets, id: \.self) { preset in
                Chip(title: lang.duration(preset.count, preset.unit), selected: !customCycle && cycle == preset) {
                    cycle = preset
                    customCycle = false
                }
            }
            Chip(title: lang.custom, icon: "slider.horizontal.3", selected: customCycle) { customCycle = true }
        }
        if customCycle {
            VStack(spacing: 10) {
                HStack {
                    IconButton(icon: "minus", label: lang.fewer) { cycle.count = max(1, cycle.count - 1) }
                    Text(lang.duration(cycle.count, cycle.unit)).font(.bonbil(17, .bold)).frame(maxWidth: .infinity)
                    IconButton(icon: "plus", label: lang.greater) { cycle.count = min(365, cycle.count + 1) }
                }
                HStack(spacing: 6) {
                    ForEach(Cycle.Unit.allCases, id: \.self) { unit in
                        Chip(title: lang.unitName(unit).capitalized, selected: cycle.unit == unit) { cycle.unit = unit }
                    }
                }
            }
            .card(padding: 12)
        }
    }

    /// Scroll after the calendar has been laid out, so that all its dates are visible.
    private func showCalendar(_ scroll: ScrollViewProxy) {
        DispatchQueue.main.async { withAnimation(.spring(duration: 0.35)) { scroll.scrollTo("due", anchor: .top) } }
    }

    private var footer: some View {
        HStack(spacing: 9) {
            if let original {
                if confirmingDelete {
                    Button(lang.confirmDelete) { delete(original.id) }.buttonStyle(.pill(.danger))
                    Button(lang.cancel) { confirmingDelete = false }.buttonStyle(.pill())
                } else {
                    IconButton(icon: "trash", label: lang.delete, diameter: 38) { confirmingDelete = true }
                }
            }
            if !confirmingDelete {
                Button(lang.save, action: submit).buttonStyle(.pill(.filled, .large, wide: true))
                    .keyboardShortcut(.defaultAction).disabled(!isValid)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 18).padding(.vertical, 14)
    }

    private func group(_ title: String, @ViewBuilder _ content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.bonbil(13, .semibold)).foregroundStyle(.secondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func hint(_ text: String, isError: Bool = false) -> some View {
        Text(text).font(.bonbil(12)).foregroundStyle(isError ? Color.red : .secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func submit() {
        guard isValid, let parsedAmount else { return }
        var sub = original ?? Subscription(name: trimmedName, amount: parsedAmount, currency: currency, cycle: cycle, due: due)
        sub.name = trimmedName
        sub.amount = parsedAmount
        sub.currency = currency
        sub.payURL = trimmedLink.isEmpty ? nil : trimmedLink
        sub.group = chosenGroup
        sub.reschedule(due: due, cycle: cycle)
        save(sub)
    }
}

/// The currency follows Settings. It can be changed here for a single subscription,
/// such as a foreign service that bills in dollars.
private struct CurrencyMenu: View {
    @Binding var currency: SubscriptionCore.Currency
    @Environment(\.lang) private var lang

    var body: some View {
        Menu {
            Picker(lang.currency, selection: $currency) {
                ForEach(SubscriptionCore.Currency.choices, id: \.self) { Text("\($0.name(lang)) (\($0.symbol))").tag($0) }
            }
            .pickerStyle(.inline).labelsHidden()
        } label: {
            HStack(spacing: 5) {
                Text(currency.symbol).font(.bonbil(16, .bold))
                Image(systemName: "chevron.down").font(.system(size: 9, weight: .bold)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 13).frame(height: 42)
            .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Color.primary.opacity(0.055)))
            .contentShape(Rectangle())
        }
        .menuStyle(.button).buttonStyle(.plain).menuIndicator(.hidden).fixedSize()
        .help(currency.name(lang)).accessibilityLabel("\(lang.currency): \(currency.name(lang))")
    }
}
