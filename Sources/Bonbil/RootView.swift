import SubscriptionCore
import SwiftUI

/// Window content: the splash, then the introduction (once) or the main app.
struct RootView: View {
    static let size = NSSize(width: 860, height: 620)

    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    let updates: Updates
    let finishOnboarding: () -> Void

    var body: some View {
        ZStack {
            SoftBackground()
            switch state.phase {
            case .splash:
                SplashView(isFirstRun: !preferences.value.onboardingDone) {
                    withAnimation(.easeInOut(duration: 0.35)) {
                        state.phase = preferences.value.onboardingDone ? .main : .onboarding
                    }
                }
                .transition(.opacity)
            case .onboarding:
                OnboardingView(store: store, preferences: preferences, reminders: reminders) {
                    finishOnboarding()
                    withAnimation(.easeInOut(duration: 0.35)) { state.phase = .main }
                }
                .transition(.opacity)
            case .main:
                MainView(state: state, store: store, preferences: preferences, reminders: reminders, updates: updates)
                    .transition(.opacity)
            }
        }
        .frame(minWidth: 760, maxWidth: .infinity, minHeight: 560, maxHeight: .infinity)
        .ignoresSafeArea()
        .bonbilStyle(preferences.value)
    }
}

/// Where the selected sidebar item is.
private struct SelectedItemKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil
    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) { value = value ?? nextValue() }
}

struct MainView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    let updates: Updates
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VStack(spacing: 0) {
                Alerts(store: store, preferences: preferences, reminders: reminders, updates: updates).padding(.top, 14)
                Group {
                    switch state.page {
                    case .home: HomeView(state: state, store: store, preferences: preferences)
                    case .subscriptions: SubscriptionsView(state: state, store: store)
                    case .calendar: CalendarView(state: state, store: store)
                    case .spending: SpendingView(state: state, store: store, preferences: preferences)
                    case .settings: SettingsView(state: state, store: store, preferences: preferences, reminders: reminders, updates: updates)
                    case .support: SupportView()
                    }
                }
                .pageEntrance().id(state.page)
                if let paid = store.lastPaid, state.page == .home || state.page == .subscriptions { UndoBar(paid: paid, store: store) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        // Same as in the panel: an outdated form must not overwrite changes made elsewhere.
        .onChange(of: store.subscriptions) {
            if let sub = state.editing?.subscription, !store.subscriptions.contains(sub) { state.editing = nil }
        }
        .sheet(item: $state.editing) { editing in
            FormView(original: editing.subscription, today: store.today, currency: preferences.value.currency,
                     groups: Subscription.groups(in: store.subscriptions), group: editing.group,
                     save: { store.save($0); state.editing = nil },
                     delete: { store.delete($0); state.editing = nil },
                     cancel: { state.editing = nil })
                .frame(width: 430, height: 600)
                .bonbilStyle(preferences.value)
        }
        .sheet(isPresented: Binding(get: { state.news != nil }, set: { if !$0 { closeNews() } })) {
            if let version = state.news { WhatsNewView(version: version, close: closeNews).bonbilStyle(preferences.value) }
        }
    }

    private func closeNews() {
        guard let version = state.news else { return }
        preferences.value.seenVersion = version
        state.news = nil
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 5) {
            item(.home, lang.home, "house.fill")
            item(.subscriptions, lang.subscriptions, "creditcard.fill")
            item(.calendar, lang.calendar, "calendar")
            item(.spending, lang.spending, "chart.bar.fill")
            item(.settings, lang.settings, "gearshape.fill")
            Spacer()
            item(.support, lang.support, "heart.fill")
        }
        // One capsule behind all items, which glides to the selected one. Only its offset moves, so the page is not laid out again.
        .backgroundPreferenceValue(SelectedItemKey.self) { anchor in
            GeometryReader { space in
                if let anchor {
                    Capsule().fill(color.accent.gradient)
                        .frame(width: space[anchor].width, height: space[anchor].height)
                        .offset(x: space[anchor].minX, y: space[anchor].minY)
                        .animation(reduceMotion ? nil : .spring(duration: 0.34, bounce: 0.2), value: state.page)
                }
            }
        }
        .padding(.horizontal, 12).padding(.top, 52).padding(.bottom, 16)
        .frame(width: 196)
        .background(Color.primary.opacity(0.035))
    }

    private func item(_ page: AppState.Page, _ title: String, _ icon: String) -> some View {
        let selected = state.page == page
        return Button { state.page = page } label: {
            HStack(spacing: 10) {
                SidebarIcon(page: page, name: icon, selected: selected)
                Text(title).font(.bonbil(14, .semibold)).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .foregroundStyle(selected ? Color.white : .primary.opacity(0.8))
            // Turns white when the capsule arrives, not before.
            .animation(reduceMotion ? nil : .easeInOut(duration: 0.12).delay(selected ? 0.1 : 0), value: selected)
            .anchorPreference(key: SelectedItemKey.self, value: .bounds) { selected ? $0 : nil }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
