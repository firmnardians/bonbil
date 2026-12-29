/// Ekspresi maskot; nama kasusnya sama dengan nama file gambar di Resources/Mascot.
public enum Mood: String, CaseIterable, Sendable {
    case senang, tidur, kaget, kesal

    public init(subscriptions: [Subscription], today: Day) {
        if subscriptions.isEmpty { self = .senang }
        else if subscriptions.contains(where: { $0.due < today }) { self = .kesal }
        else if subscriptions.contains(where: { $0.due == today }) { self = .kaget }
        else { self = .tidur }
    }
}
