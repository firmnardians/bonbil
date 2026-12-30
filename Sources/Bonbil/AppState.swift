import SubscriptionCore
import SwiftUI

// Combine and SwiftUI use these names too.
typealias Subscription = SubscriptionCore.Subscription
typealias DueSection = SubscriptionCore.Section

@MainActor
final class AppState: ObservableObject {
    enum Phase { case splash, onboarding, main }
    enum Page: CaseIterable { case home, subscriptions, calendar, spending, settings, support }

    /// The sheet for adding or editing a subscription in the main window.
    struct Editing: Identifiable {
        let id = UUID()
        let subscription: Subscription?
        /// Filled in for a new subscription.
        var group: String?
    }

    @Published var phase: Phase
    @Published var page: Page = .home
    @Published var editing: Editing?
    /// The only group listed on the Subscriptions page, or all of them.
    @Published var group: String?
    /// The version whose changes are shown after an update.
    @Published var news: String?

    init(phase: Phase = .splash) { self.phase = phase }
}

private struct LanguageKey: EnvironmentKey { static let defaultValue = Language.en }
private struct MascotColorKey: EnvironmentKey { static let defaultValue = Preferences.MascotColor.orange }

extension EnvironmentValues {
    var lang: Language {
        get { self[LanguageKey.self] }
        set { self[LanguageKey.self] = newValue }
    }
    var mascotColor: Preferences.MascotColor {
        get { self[MascotColorKey.self] }
        set { self[MascotColorKey.self] = newValue }
    }
}

extension View {
    func bonbilStyle(_ preferences: Preferences) -> some View {
        environment(\.lang, preferences.language)
            .environment(\.mascotColor, preferences.mascotColor)
            .environment(\.locale, preferences.language.locale)
            .tint(preferences.mascotColor.accent)
    }
}
