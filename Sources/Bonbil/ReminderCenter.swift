import AppKit
import ServiceManagement
import SubscriptionCore
import UserNotifications

@MainActor
final class ReminderCenter: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published private(set) var isDenied = false
    @Published private(set) var opensAtLogin = false
    /// macOS refuses a copy of Bonbil while its login list still holds another copy from a different folder.
    @Published var isLoginBlocked = false

    var onOpen: (() -> Void)?
    private let store: SubscriptionStore
    private let preferences: PreferencesStore
    private var lastPlan: ([Reminder], Set<String>, Language)?
    /// Nil when running outside an .app bundle, because UNUserNotificationCenter would crash there.
    private let center: UNUserNotificationCenter?
    private var pending: Task<Void, Never>?

    private static let category = "bill"
    private static let payAction = "pay"
    private static let paidAction = "paid"

    private var lang: Language { preferences.value.language }

    init(store: SubscriptionStore, preferences: PreferencesStore) {
        self.store = store
        self.preferences = preferences
        center = Bundle.main.bundleURL.pathExtension == "app" ? .current() : nil
        super.init()
        opensAtLogin = center != nil && SMAppService.mainApp.status == .enabled
    }

    /// Notification permission is requested after the introduction, not when the app first opens.
    func start() {
        center?.delegate = self
        if preferences.value.onboardingDone && preferences.value.remindersEnabled { requestPermission() }
    }

    func requestPermission() {
        center?.requestAuthorization(options: [.alert, .sound]) { [weak self] _, _ in
            Task { @MainActor in
                self?.refreshPermission()
                self?.lastPlan = nil
                self?.reschedule()
            }
        }
    }

    /// The user can change notification permission and "Open at login" in System Settings at any time.
    func refreshPermission() {
        let login = center != nil && SMAppService.mainApp.status == .enabled
        if login != opensAtLogin { opensAtLogin = login }
        center?.getNotificationSettings { [weak self] settings in
            let denied = settings.authorizationStatus == .denied
            Task { @MainActor in
                guard let self, self.isDenied != denied else { return }
                self.isDenied = denied
                if !denied {
                    self.lastPlan = nil
                    self.reschedule()
                }
            }
        }
    }

    func reschedule() {
        guard let center, preferences.value.onboardingDone else { return }
        let plan = Reminder.plan(for: store.subscriptions, now: Date(), preferences: preferences.value)
        let currentDues = Set(store.subscriptions.map { "\($0.id.uuidString)|\($0.due)" })
        if let last = lastPlan, last.0 == plan, last.1 == currentDues, last.2 == lang { return }
        lastPlan = (plan, currentDues, lang)
        center.setNotificationCategories([
            UNNotificationCategory(
                identifier: Self.category,
                actions: [
                    UNNotificationAction(identifier: Self.payAction, title: lang.pay, options: [.foreground]),
                    UNNotificationAction(identifier: Self.paidAction, title: lang.markPaid),
                ],
                intentIdentifiers: [])
        ])
        // Run in order, so that two scheduling passes close together do not overwrite each other.
        let previous = pending
        pending = Task {
            await previous?.value
            // Remove only outdated reminders, so the others survive if the app quits halfway.
            let wanted = Set(plan.map(\.id))
            let obsolete = await center.pendingNotificationRequests().map(\.identifier).filter { !wanted.contains($0) }
            center.removePendingNotificationRequests(withIdentifiers: obsolete)
            for reminder in plan {
                let content = UNMutableNotificationContent()
                content.title = reminder.title
                content.body = reminder.body
                content.sound = .default
                content.categoryIdentifier = Self.category
                content.userInfo = ["id": reminder.subscriptionID.uuidString, "due": reminder.due.description]
                let when = DateComponents(year: reminder.fireDay.year, month: reminder.fireDay.month,
                                          day: reminder.fireDay.day, hour: reminder.hour)
                try? await center.add(UNNotificationRequest(
                    identifier: reminder.id, content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
            }
            // Clear notifications for bills that have been paid or deleted.
            let stale = await center.deliveredNotifications().map(\.request.identifier).filter { id in
                !currentDues.contains(id.split(separator: "|").prefix(2).joined(separator: "|"))
            }
            center.removeDeliveredNotifications(withIdentifiers: stale)
        }
    }

    func setOpensAtLogin(_ on: Bool) {
        do {
            on ? try SMAppService.mainApp.register() : try SMAppService.mainApp.unregister()
            isLoginBlocked = false
        } catch {
            isLoginBlocked = on && SMAppService.mainApp.status != .requiresApproval
        }
        opensAtLogin = SMAppService.mainApp.status == .enabled
        if SMAppService.mainApp.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
    }

    func openLoginItems() { SMAppService.openSystemSettingsLoginItems() }

    func openNotificationSettings() {
        let id = Bundle.main.bundleIdentifier ?? ""
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension?id=\(id)")!)
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            willPresent notification: UNNotification) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }

    nonisolated func userNotificationCenter(_ center: UNUserNotificationCenter,
                                            didReceive response: UNNotificationResponse) async {
        let info = response.notification.request.content.userInfo
        let id = (info["id"] as? String).flatMap(UUID.init(uuidString:))
        let due = info["due"] as? String
        let action = response.actionIdentifier
        await handle(action, id: id, due: due)
    }

    private func handle(_ action: String, id: UUID?, due: String?) {
        let sub = store.subscriptions.first { $0.id == id && $0.due.description == due }
        switch action {
        case Self.paidAction:
            if let sub { store.markPaid(sub.id, expectedDue: sub.due) }
        case Self.payAction:
            if let link = sub?.link { NSWorkspace.shared.open(link) } else { onOpen?() }
        case UNNotificationDefaultActionIdentifier:
            onOpen?()
        default:
            break
        }
    }
}
