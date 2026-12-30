import SubscriptionCore
import SwiftUI

/// Compact panel that opens from the menu bar.
struct PopoverView: View {
    static let size = NSSize(width: 380, height: 560)

    enum Page: Equatable {
        case list
        case form(Subscription?)
    }

    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    let updates: Updates
    let openApp: () -> Void
    @ViewState private var page: Page

    init(store: SubscriptionStore, preferences: PreferencesStore, reminders: ReminderCenter, updates: Updates,
         page: Page = .list, openApp: @escaping () -> Void = {}) {
        self.store = store
        self.preferences = preferences
        self.reminders = reminders
        self.updates = updates
        self.openApp = openApp
        _page = ViewState(initialValue: page)
    }

    private var lang: Language { preferences.value.language }

    var body: some View {
        Group {
            switch page {
            case .list: list
            case .form(let sub):
                FormView(original: sub, today: store.today, currency: preferences.value.currency, groups: Subscription.groups(in: store.subscriptions),
                         save: { store.save($0); page = .list },
                         delete: { store.delete($0); page = .list },
                         cancel: { page = .list })
            }
        }
        .frame(width: Self.size.width, height: Self.size.height)
        // The subscription changed elsewhere, such as from a notification: close the form so it cannot overwrite the change.
        .onChange(of: store.subscriptions) {
            if case .form(let sub?) = page, !store.subscriptions.contains(sub) { page = .list }
        }
        // A custom background that extends into the panel's arrow, so text stays readable over any wallpaper.
        .background(SoftBackground().padding(-20))
        .bonbilStyle(preferences.value)
    }

    private var list: some View {
        VStack(spacing: 0) {
            header
            Alerts(store: store, preferences: preferences, reminders: reminders, updates: updates)
            if store.subscriptions.isEmpty {
                empty
            } else {
                SectionedList(store: store) { page = .form($0) }
            }
            if let paid = store.lastPaid { UndoBar(paid: paid, store: store) }
            Button(action: openApp) { Label(lang.openApp, systemImage: "macwindow") }
                .buttonStyle(.pill(.soft, wide: true))
                .padding(.horizontal, 16).padding(.bottom, 14).padding(.top, 4)
        }
    }

    private var header: some View {
        let due = store.items(in: .overdue) + store.items(in: .today)
        return HStack(spacing: 11) {
            if !store.subscriptions.isEmpty {
                BonbilView(mood: Mood(subscriptions: store.subscriptions, today: store.today), size: 54)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(Wording.headline(store.subscriptions, today: store.today, lang)).font(.bonbil(16, .bold))
                Text(due.isEmpty ? Wording.date(store.today, lang) : Money.total(due))
                    .font(.bonbil(13)).foregroundStyle(.secondary)
            }
            Spacer()
            if !store.subscriptions.isEmpty {
                IconButton(icon: "plus", label: lang.add, filled: true, diameter: 34) { page = .form(nil) }.keyboardShortcut("n")
            }
        }
        .padding(16)
    }

    private var empty: some View {
        VStack(spacing: 14) {
            BonbilView(mood: .happy, size: 150, alive: true)
            Text(lang.trackHere).font(.bonbil(14)).multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button { page = .form(nil) } label: { Label(lang.addFirst, systemImage: "plus") }
                .buttonStyle(.pill(.filled, .large))
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
