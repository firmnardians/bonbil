import SubscriptionCore
import SwiftUI

struct HomeView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @ObservedObject var preferences: PreferencesStore
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    var body: some View {
        let mood = Mood(subscriptions: store.subscriptions, today: store.today)
        let due = store.items(in: .overdue) + store.items(in: .today)
        let week = store.items(in: .week)
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 20) {
                    BonbilView(mood: mood, size: 128, alive: true)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(lang.greeting(hour: Calendar.current.component(.hour, from: Date()), name: preferences.value.nickname))
                            .font(.bonbil(27, .bold)).lineLimit(2)
                        Text(Wording.remark(store.subscriptions, today: store.today, lang))
                            .font(.bonbil(15)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                        if store.subscriptions.isEmpty {
                            Button { state.editing = .init(subscription: nil) } label: { Label(lang.addFirst, systemImage: "plus") }
                                .buttonStyle(.pill(.filled, .large)).padding(.top, 8)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.bottom, 4)
                if !store.subscriptions.isEmpty {
                    HStack(spacing: 12) {
                        summary(lang.toPayNow, due, highlighted: !due.isEmpty)
                        summary(lang.next7Days, week, highlighted: false)
                    }
                    if due.isEmpty && week.isEmpty, let next = store.sorted.first {
                        Text(lang.upNext(next.name, Wording.date(next.due, lang))).font(.bonbil(14)).foregroundStyle(.secondary)
                    }
                    ForEach(due + week) { sub in
                        SubscriptionRow(sub: sub, store: store) { state.editing = .init(subscription: sub) }
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func summary(_ title: String, _ items: [Subscription], highlighted: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.bonbil(13, .semibold)).opacity(0.8)
            Text(items.isEmpty ? "–" : Money.total(items)).font(.bonbil(21, .bold)).minimumScaleFactor(0.6).lineLimit(1)
            Text(lang.bills(items.count)).font(.bonbil(12)).opacity(0.75)
        }
        .foregroundStyle(highlighted ? Color.white : .primary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(highlighted ? 16 : 0)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(highlighted ? AnyShapeStyle(color.accent.gradient) : AnyShapeStyle(.clear)))
        .modifier(OptionalCard(enabled: !highlighted))
    }

    private struct OptionalCard: ViewModifier {
        let enabled: Bool
        func body(content: Content) -> some View {
            if enabled { content.card(padding: 16, radius: 20) } else { content }
        }
    }
}

struct SubscriptionsView: View {
    @ObservedObject var state: AppState
    @ObservedObject var store: SubscriptionStore
    @Environment(\.lang) private var lang
    @ViewState private var query = ""

    var body: some View {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let matches = { (sub: Subscription) in needle.isEmpty || sub.name.localizedCaseInsensitiveContains(needle) }
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text(lang.subscriptions).font(.bonbil(24, .bold)).lineLimit(1)
                Spacer()
                if !store.subscriptions.isEmpty {
                    SoftField(label: lang.search, prompt: lang.search, text: $query).frame(width: 170)
                }
                Button { state.editing = .init(subscription: nil) } label: { Label(lang.add, systemImage: "plus") }
                    .buttonStyle(.pill(.filled)).keyboardShortcut("n")
            }
            .padding(.horizontal, 22).padding(.top, 24).padding(.bottom, 8)
            if store.subscriptions.isEmpty {
                message(.senang, lang.remarkEmpty)
            } else if !store.subscriptions.contains(where: matches) {
                message(.kaget, lang.noMatch(needle))
            } else {
                SectionedList(store: store, matches: matches) { state.editing = .init(subscription: $0) }.padding(.horizontal, 4)
            }
        }
    }

    private func message(_ mood: Mood, _ text: String) -> some View {
        VStack(spacing: 12) {
            BonbilView(mood: mood, size: 140, alive: true)
            Text(text).font(.bonbil(15)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

/// Isi alamatnya di sini. Tombol dengan alamat kosong tidak ditampilkan.
enum SupportLinks {
    static let donate: URL? = nil      // mis. URL(string: "https://saweria.co/nama")
    static let repository: URL? = nil  // mis. URL(string: "https://github.com/nama/bonbil")
    static let feedback: URL? = nil    // mis. URL(string: "https://github.com/nama/bonbil/issues")
}

struct SupportView: View {
    @Environment(\.lang) private var lang

    var body: some View {
        VStack(spacing: 14) {
            BonbilView(mood: .senang, size: 170, alive: true)
            Text(lang.support).font(.bonbil(26, .bold))
            Text(lang.supportBody).font(.bonbil(15)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            VStack(spacing: 10) {
                if let url = SupportLinks.donate {
                    Button { NSWorkspace.shared.open(url) } label: { Label(lang.buyCoffee, systemImage: "cup.and.saucer.fill") }
                        .buttonStyle(.pill(.filled, .large, wide: true))
                }
                if let url = SupportLinks.repository {
                    Button { NSWorkspace.shared.open(url) } label: { Label(lang.starOnGitHub, systemImage: "star.fill") }
                        .buttonStyle(.pill(.soft, .large, wide: true))
                }
                ShareLink(item: SupportLinks.repository.map { "\(lang.shareText) \($0.absoluteString)" } ?? lang.shareText) {
                    Label(lang.share, systemImage: "square.and.arrow.up")
                }
                .buttonStyle(.pill(SupportLinks.donate == nil ? .filled : .soft, .large, wide: true))
                if let url = SupportLinks.feedback {
                    Button { NSWorkspace.shared.open(url) } label: { Label(lang.feedback, systemImage: "ladybug.fill") }
                        .buttonStyle(.pill(.soft, .large, wide: true))
                }
            }
            .frame(width: 300).padding(.top, 8)
        }
        .padding(30)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
