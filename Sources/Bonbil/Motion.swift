import SwiftUI

// Small, one-time movements. All of them respect Reduce Motion in System Settings.

private struct PageShownKey: EnvironmentKey { static let defaultValue = true }

extension EnvironmentValues {
    /// False only for the first moment of a page. Items added later appear without an entrance.
    fileprivate var pageShown: Bool {
        get { self[PageShownKey.self] }
        set { self[PageShownKey.self] = newValue }
    }
}

/// How one part of a page arrives when the page opens.
enum Entrance {
    case rise, slide, pop, unfold, hop, grow

    fileprivate var offset: CGSize {
        switch self {
        case .rise: CGSize(width: 0, height: 14)
        case .slide: CGSize(width: 26, height: 0)
        case .hop: CGSize(width: 0, height: -34)
        case .pop, .unfold, .grow: .zero
        }
    }

    fileprivate var scale: CGSize {
        switch self {
        case .pop: CGSize(width: 0.5, height: 0.5)
        case .unfold: CGSize(width: 1, height: 0.92)
        case .grow: CGSize(width: 1, height: 0.05)
        case .rise, .slide, .hop: CGSize(width: 1, height: 1)
        }
    }

    fileprivate var anchor: UnitPoint { self == .unfold ? .top : self == .grow ? .bottom : .center }

    fileprivate var bounce: Double { self == .hop ? 0.5 : self == .pop ? 0.35 : 0.12 }
}

private struct EntranceModifier: ViewModifier {
    let entrance: Entrance
    let order: Int
    @Environment(\.pageShown) private var shown
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        let moved = !shown && !reduceMotion
        content
            .scaleEffect(moved ? entrance.scale : CGSize(width: 1, height: 1), anchor: entrance.anchor)
            .offset(moved ? entrance.offset : .zero)
            .opacity(shown ? 1 : 0)
            .animation(.spring(duration: 0.42, bounce: entrance.bounce).delay(reduceMotion ? 0 : Double(min(order, 9)) * 0.035), value: shown)
    }
}

private struct PageEntranceModifier: ViewModifier {
    @ViewState private var shown = false

    func body(content: Content) -> some View {
        content.environment(\.pageShown, shown).onAppear { shown = true }
    }
}

extension View {
    /// Plays the entrances inside this page once, when it opens.
    func pageEntrance() -> some View { modifier(PageEntranceModifier()) }

    /// Parts with a higher `order` arrive slightly later.
    func enter(_ entrance: Entrance, _ order: Int = 0) -> some View { modifier(EntranceModifier(entrance: entrance, order: order)) }
}

/// Sidebar icon that makes its own small move when its page is opened.
struct SidebarIcon: View {
    let page: AppState.Page
    let name: String
    let selected: Bool
    @ViewState private var plays = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Image(systemName: name)
            .font(.system(size: 13, weight: .semibold)).frame(width: 20)
            .keyframeAnimator(initialValue: 0.0, trigger: plays) { icon, amount in
                icon
                    .offset(y: page == .home ? -5 * amount : 0)
                    .rotationEffect(.degrees(page == .subscriptions ? -16 * amount : page == .settings ? 70 * amount : 0))
                    // Like a page being lifted. Not a 3D rotation: that one is drawn in the wrong place in window captures.
                    .scaleEffect(x: 1, y: page == .calendar ? 1 - 0.6 * amount : 1, anchor: .top)
                    .scaleEffect(x: 1, y: page == .spending ? 1 - 0.55 * amount : 1, anchor: .bottom)
                    .scaleEffect(page == .support ? 1 + 0.3 * amount : 1)
            } keyframes: { _ in
                CubicKeyframe(1, duration: 0.14)
                SpringKeyframe(0, duration: 0.5, spring: .init(duration: 0.35, bounce: 0.45))
            }
            .onChange(of: selected) { if selected && !reduceMotion { plays += 1 } }
    }
}
