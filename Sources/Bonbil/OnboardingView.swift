import SubscriptionCore
import SwiftUI

struct OnboardingView: View {
    enum Step: Int, CaseIterable { case hello, moods, first, menuBar }

    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @ObservedObject var reminders: ReminderCenter
    let finish: () -> Void

    @Environment(\.lang) private var lang
    @ViewState private var step: Step
    @ViewState private var template: SubscriptionTemplate?
    /// Counts only what is added here, so the "noted" message does not appear when the introduction is replayed.
    @ViewState private var added = false
    @ViewState private var showInMenuBar: Bool
    @ViewState private var remind: Bool
    @ViewState private var openAtLogin: Bool
    @FocusState private var nameFocused: Bool

    init(store: SubscriptionStore, preferences: PreferencesStore, reminders: ReminderCenter,
         step: Step = .hello, finish: @escaping () -> Void) {
        self.store = store
        self.preferences = preferences
        self.reminders = reminders
        self.finish = finish
        _step = ViewState(initialValue: step)
        _showInMenuBar = ViewState(initialValue: preferences.value.showInMenuBar)
        _remind = ViewState(initialValue: preferences.value.remindersEnabled)
        _openAtLogin = ViewState(initialValue: reminders.opensAtLogin)
    }

    private var name: String { preferences.value.nickname.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Image(systemName: "globe").foregroundStyle(.secondary)
                LanguagePicker(language: $preferences.value.language)
            }
            .padding(14)
            Group {
                switch step {
                case .hello: hello
                case .moods: moods
                case .first: first
                case .menuBar: menuBar
                }
            }
            .frame(maxWidth: 520, maxHeight: .infinity)
            .id(step)
            .transition(.opacity)
            footer
        }
        .sheet(item: $template) { template in
            FormView(original: nil, template: template, today: store.today, currency: preferences.value.currency,
                     save: { store.save($0); added = true; self.template = nil },
                     delete: { _ in }, cancel: { self.template = nil })
                .frame(width: 430, height: 600)
                .bonbilStyle(preferences.value)
        }
    }

    private var hello: some View {
        VStack(spacing: 15) {
            BonbilView(mood: .happy, size: 180, alive: true)
            title(lang.helloTitle)
            detail(lang.helloBody)
            SoftField(label: lang.nickname, prompt: lang.nickname, text: $preferences.value.nickname, large: true, centered: true)
                .frame(width: 260).focused($nameFocused).onSubmit(next)
                .onAppear { nameFocused = true }
            primary(name.isEmpty ? lang.next : lang.niceToMeet, next)
        }
    }

    private var moods: some View {
        VStack(spacing: 18) {
            title(lang.moodsTitle(name))
            detail(lang.moodsBody)
            HStack(spacing: 14) {
                face(.asleep, lang.asleep, lang.allGood)
                face(.surprised, lang.surprised, lang.dueToday)
                face(.grumpy, lang.grumpy, lang.somethingLate)
            }
            primary(lang.gotIt, next)
        }
    }

    private var first: some View {
        VStack(spacing: 16) {
            BonbilView(mood: added ? .happy : .surprised, size: 130, alive: true)
            title(added ? lang.addedTitle : lang.firstTitle)
            detail(added ? lang.addedBody(store.subscriptions.count) : lang.firstBody)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(SubscriptionTemplate.all(lang)) { item in
                    Button { template = item } label: {
                        HStack(spacing: 9) {
                            Image(systemName: item.icon).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(item.color.gradient))
                            Text(item.label).font(.bonbil(13.5, .semibold)).lineLimit(2).minimumScaleFactor(0.85)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .frame(height: 34).card(padding: 10, radius: 16).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            if added {
                primary(lang.next, next)
            } else {
                Button(lang.maybeLater, action: next).buttonStyle(.pill())
            }
        }
    }

    private var menuBar: some View {
        VStack(spacing: 16) {
            BonbilView(mood: .happy, size: 140, alive: true)
            title(lang.menuBarTitle)
            detail(lang.menuBarBody)
            VStack(spacing: 12) {
                option("menubar.rectangle", lang.showInMenuBar, $showInMenuBar)
                option("bell.fill", lang.sendReminders, $remind)
                option("power", lang.openAtLogin, $openAtLogin).disabled(!showInMenuBar)
            }
            .card(padding: 16).frame(width: 330)
            primary(lang.letsGo) {
                preferences.value.showInMenuBar = showInMenuBar
                preferences.value.remindersEnabled = remind
                let login = showInMenuBar && openAtLogin
                if login != reminders.opensAtLogin { reminders.setOpensAtLogin(login) }
                finish()
            }
        }
    }

    private var footer: some View {
        ZStack {
            HStack(spacing: 7) {
                ForEach(Step.allCases, id: \.self) { item in
                    Capsule().frame(width: item == step ? 22 : 8, height: 8)
                        .foregroundStyle(item == step ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary))
                }
            }
            HStack {
                if step != .hello {
                    Button { move(-1) } label: { Label(lang.back, systemImage: "chevron.left") }.buttonStyle(.pill(.soft, .small))
                }
                Spacer()
            }
        }
        .frame(height: 30).padding(18)
    }

    private func next() { move(1) }

    private func move(_ delta: Int) {
        guard let target = Step(rawValue: step.rawValue + delta) else { return }
        withAnimation(.spring(duration: 0.35)) { step = target }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.bonbil(27, .bold)).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
    }

    private func detail(_ text: String) -> some View {
        Text(text).font(.bonbil(16)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func primary(_ text: String, _ action: @escaping () -> Void) -> some View {
        Button(text, action: action).buttonStyle(.pill(.filled, .large)).keyboardShortcut(.defaultAction).padding(.top, 4)
    }

    private func option(_ icon: String, _ text: String, _ value: Binding<Bool>) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).font(.system(size: 13, weight: .semibold)).foregroundStyle(.tint).frame(width: 20)
            Text(text).font(.bonbil(14, .medium))
            Spacer()
            Toggle(text, isOn: value).labelsHidden().toggleStyle(.switch)
        }
    }

    private func face(_ mood: Mood, _ name: String, _ meaning: String) -> some View {
        VStack(spacing: 3) {
            BonbilView(mood: mood, size: 104)
            Text(name).font(.bonbil(15, .bold))
            Text(meaning).font(.bonbil(12.5)).foregroundStyle(.secondary).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(width: 124)
        .card(padding: 10)
    }
}

struct SubscriptionTemplate: Identifiable {
    let id: Int
    let label: String
    let icon: String
    let color: Color
    let name: String
    var cycle = Cycle(1, .month)

    static func all(_ lang: Language) -> [SubscriptionTemplate] {
        // General categories instead of brand names, so that Bonbil does not seem to promote any product.
        [(lang.music, "music.note", Color.green), (lang.moviesAndTV, "popcorn.fill", .red),
         (lang.internet, "wifi", .orange), (lang.aiSubscription, "sparkles", .purple),
         (lang.onlineCourse, "graduationcap.fill", .blue)]
            .enumerated().map { .init(id: $0, label: $1.0, icon: $1.1, color: $1.2, name: $1.0) }
            + [.init(id: 5, label: lang.other, icon: "plus", color: .gray, name: "")]
    }
}
