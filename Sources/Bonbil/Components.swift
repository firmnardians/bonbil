import SubscriptionCore
import SwiftUI

/// Subscriptions grouped by due date, used in the main window and the menu bar panel.
struct SectionedList: View {
    @ObservedObject var store: SubscriptionStore
    var matches: (Subscription) -> Bool = { _ in true }
    let edit: (Subscription) -> Void
    @Environment(\.lang) private var lang

    var body: some View {
        ScrollView {
            // Not a LazyVStack: it does not redraw cards that move to another group, such as after a date change.
            let shown = DueSection.allCases.flatMap { store.items(in: $0).filter(matches) }.map(\.id)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(DueSection.allCases, id: \.self) { section in
                    let items = store.items(in: section).filter(matches)
                    if let first = items.first.flatMap({ shown.firstIndex(of: $0.id) }) {
                        // As wide as one card, so the total stays close to its title.
                        CardGrid(spacing: 8) {
                            HStack {
                                Text(Wording.section(section, lang)).foregroundStyle(section == .overdue ? Color.red : .primary)
                                Spacer()
                                Text(Money.total(items)).foregroundStyle(.secondary)
                            }
                            .font(.bonbil(13, .bold)).lineLimit(1).minimumScaleFactor(0.8)
                            .padding(.horizontal, 4).padding(.top, 8)
                            .enter(.slide, first)
                        }
                        CardGrid(spacing: 8) {
                            ForEach(Array(items.enumerated()), id: \.element.id) { index, sub in
                                SubscriptionRow(sub: sub, store: store) { edit(sub) }.enter(.slide, first + index)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16).padding(.bottom, 16)
        }
        .frame(maxHeight: .infinity)
    }
}

/// Card for one subscription. Bills due soon show payment buttons; later ones stay compact.
struct SubscriptionRow: View {
    let sub: Subscription
    @ObservedObject var store: SubscriptionStore
    let edit: () -> Void
    @Environment(\.lang) private var lang
    @ViewState private var hovering = false

    var body: some View {
        let section = DueSection(due: sub.due, today: store.today)
        VStack(spacing: 11) {
            Button(action: edit) {
                HStack(spacing: 10) {
                    Avatar(name: sub.name)
                    // Two lines, so a long date does not take room from the name.
                    VStack(spacing: 3) {
                        HStack(spacing: 6) {
                            Text(sub.name).font(.bonbil(14, .semibold)).lineLimit(1).minimumScaleFactor(0.85)
                            if let group = sub.group { GroupTag(name: group) }
                            Spacer(minLength: 0)
                            badge(section).fixedSize()
                        }
                        HStack(spacing: 6) {
                            Text(Wording.price(sub, lang)).font(.bonbil(12)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
                            Spacer(minLength: 0)
                            Text(Wording.date(sub.due, lang)).font(.bonbil(11)).foregroundStyle(.secondary).fixedSize()
                        }
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain).help(lang.edit)
            if section != .later {
                HStack(spacing: 8) {
                    if let link = sub.link {
                        Button(lang.pay) { NSWorkspace.shared.open(link) }
                            .buttonStyle(.pill(.filled, .small, wide: true)).help(link.absoluteString)
                    }
                    // Keeps its full text in narrow cards; the other button gives way.
                    Button(action: paid) { Label(lang.markPaid, systemImage: "checkmark").fixedSize() }
                        .buttonStyle(.pill(.soft, .small, wide: true))
                        .accessibilityLabel("\(lang.markPaid): \(sub.fullName)")
                }
            }
        }
        .card(padding: 12, radius: 16)
        .scaleEffect(hovering ? 1.008 : 1)
        .animation(.easeOut(duration: 0.15), value: hovering)
        .onHover { hovering = $0 }
        .contextMenu {
            Button(lang.edit, action: edit)
            if let link = sub.link { Button(lang.pay) { NSWorkspace.shared.open(link) } }
            Button(lang.markPaid, action: paid)
        }
    }

    private func paid() {
        withAnimation(.spring(duration: 0.35)) { store.markPaid(sub.id, expectedDue: sub.due) }
    }

    private func badge(_ section: DueSection) -> some View {
        let tint: Color = switch section {
        case .overdue: .red
        case .today: .orange
        case .week: .blue
        case .later: .gray
        }
        return Text(Wording.relative(sub.due, today: store.today, lang))
            .font(.bonbil(11, .bold)).foregroundStyle(section == .later ? Color.secondary : tint)
            .padding(.horizontal, 8).padding(.vertical, 3)
            .background(Capsule().fill(tint.opacity(0.15)))
    }
}

struct UndoBar: View {
    let paid: Subscription
    @ObservedObject var store: SubscriptionStore
    @Environment(\.lang) private var lang

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
            Text(lang.paidNotice(paid.fullName)).font(.bonbil(13, .medium)).lineLimit(1)
            Spacer()
            Button(lang.undo, action: store.undoLastPaid).buttonStyle(.pill(.soft, .small))
            IconButton(icon: "xmark", label: lang.close, diameter: 24, action: store.dismissUndo)
        }
        .card(padding: 10, radius: 16)
        .frame(maxWidth: 460)
        .padding(.horizontal, 16).padding(.bottom, 10)
    }
}

struct Banner: View {
    let text: String
    var icon = "bell.slash.fill"
    var button: String?
    var action: () -> Void = {}

    var body: some View {
        HStack(spacing: 9) {
            Image(systemName: icon).foregroundStyle(.orange)
            Text(text).font(.bonbil(12.5, .medium)).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 4)
            if let button { Button(button, action: action).buttonStyle(.pill(.soft, .small)) }
        }
        .padding(.horizontal, 12).padding(.vertical, 9)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.orange.opacity(0.15)))
        .padding(.horizontal, 16).padding(.bottom, 8)
    }
}

/// Tells that a new version is ready, and installs it only after a click.
struct UpdateBar: View {
    @ObservedObject var updates: Updates
    @Environment(\.lang) private var lang

    var body: some View {
        HStack(spacing: 9) {
            switch updates.phase {
            case .ready(let version):
                Image(systemName: "sparkles").foregroundStyle(.tint)
                Text(lang.updateReady(version)).font(.bonbil(13, .medium)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
                Button(lang.maybeLater) { withAnimation(.easeOut(duration: 0.2)) { updates.postpone() } }.buttonStyle(.pill(.soft, .small)).fixedSize()
                Button(lang.install, action: updates.install).buttonStyle(.pill(.filled, .small)).fixedSize()
            default:
                ProgressView().controlSize(.small)
                Text(lang.installing).font(.bonbil(13, .medium)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 4)
            }
        }
        .card(padding: 10, radius: 16)
        .frame(maxWidth: 460)
        .padding(.horizontal, 16).padding(.bottom, 8)
    }
}

/// Data, notification and update notices, shared by the main window and the panel.
struct Alerts: View {
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    @ObservedObject var updates: Updates
    @Environment(\.lang) private var lang

    var body: some View {
        if let problem = store.problem { Banner(text: problem.text(lang)) }
        if reminders.isDenied && preferences.value.remindersEnabled {
            Banner(text: lang.notificationsOff, button: lang.turnOn, action: reminders.openNotificationSettings)
        }
        switch updates.phase {
        case .ready where !updates.isPostponed, .installing: UpdateBar(updates: updates)
        case .failed(whileInstalling: true): Banner(text: lang.installFailed, icon: "exclamationmark.triangle.fill")
        default: EmptyView()
        }
    }
}
