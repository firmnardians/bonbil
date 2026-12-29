import SubscriptionCore
import SwiftUI

/// Window content: the splash, then the introduction (once) or the main app.
struct RootView: View {
    static let size = NSSize(width: 860, height: 620)

    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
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
                MainView(state: state, store: store, preferences: preferences, reminders: reminders)
                    .transition(.opacity)
            }
        }
        .frame(minWidth: 760, maxWidth: .infinity, minHeight: 560, maxHeight: .infinity)
        .ignoresSafeArea()
        .bonbilStyle(preferences.value)
    }
}

struct MainView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            VStack(spacing: 0) {
                Alerts(store: store, preferences: preferences, reminders: reminders).padding(.top, 14)
                switch state.page {
                case .home: HomeView(state: state, store: store, preferences: preferences)
                case .subscriptions: SubscriptionsView(state: state, store: store)
                case .settings: SettingsView(state: state, store: store, preferences: preferences, reminders: reminders)
                case .support: SupportView()
                }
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
                     save: { store.save($0); state.editing = nil },
                     delete: { store.delete($0); state.editing = nil },
                     cancel: { state.editing = nil })
                .frame(width: 430, height: 600)
                .bonbilStyle(preferences.value)
        }
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 5) {
            item(.home, lang.home, "house.fill")
            item(.subscriptions, lang.subscriptions, "creditcard.fill")
            item(.settings, lang.settings, "gearshape.fill")
            Spacer()
            item(.support, lang.support, "heart.fill")
        }
        .padding(.horizontal, 12).padding(.top, 52).padding(.bottom, 16)
        .frame(width: 196)
        .background(Color.primary.opacity(0.035))
    }

    private func item(_ page: AppState.Page, _ title: String, _ icon: String) -> some View {
        let selected = state.page == page
        return Button { state.page = page } label: {
            HStack(spacing: 10) {
                Image(systemName: icon).font(.system(size: 13, weight: .semibold)).frame(width: 20)
                Text(title).font(.bonbil(14, .semibold)).lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 9)
            .foregroundStyle(selected ? Color.white : .primary.opacity(0.8))
            .background(Capsule().fill(selected ? AnyShapeStyle(color.accent.gradient) : AnyShapeStyle(.clear)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
