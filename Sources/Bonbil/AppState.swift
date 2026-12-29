import SubscriptionCore
import SwiftUI

// Nama-nama ini juga dipakai Combine dan SwiftUI.
typealias Subscription = SubscriptionCore.Subscription
typealias DueSection = SubscriptionCore.Section

@MainActor
final class AppState: ObservableObject {
    enum Phase { case splash, onboarding, main }
    enum Page: CaseIterable { case home, subscriptions, settings, support }

    /// Lembar tambah/ubah langganan di jendela utama.
    struct Editing: Identifiable {
        let id = UUID()
        let subscription: Subscription?
    }

    @Published var phase: Phase
    @Published var page: Page = .home
    @Published var editing: Editing?

    init(phase: Phase = .splash) { self.phase = phase }
}

private struct LanguageKey: EnvironmentKey { static let defaultValue = Language.en }
private struct MascotColorKey: EnvironmentKey { static let defaultValue = Preferences.MascotColor.oranye }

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
