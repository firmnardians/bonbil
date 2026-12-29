/// The mascot's expressions; case names match the image file names in Resources/Mascot.
public enum Mood: String, CaseIterable, Sendable {
    case happy, asleep, surprised, grumpy

    public init(subscriptions: [Subscription], today: Day) {
        if subscriptions.isEmpty { self = .happy }
        else if subscriptions.contains(where: { $0.due < today }) { self = .grumpy }
        else if subscriptions.contains(where: { $0.due == today }) { self = .surprised }
        else { self = .asleep }
    }
}
