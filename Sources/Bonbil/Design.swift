import SubscriptionCore
import SwiftUI

// Bonbil's visual style: round, soft, and tinted with the mascot color.

extension Preferences.MascotColor {
    var accent: Color {
        switch self {
        case .orange: Color(red: 0.91, green: 0.33, blue: 0.17)
        case .pink: Color(red: 0.88, green: 0.27, blue: 0.53)
        case .purple: Color(red: 0.46, green: 0.33, blue: 0.91)
        case .blue: Color(red: 0.13, green: 0.47, blue: 0.88)
        }
    }

    func name(_ lang: Language) -> String {
        switch self {
        case .orange: lang.orange
        case .pink: lang.pink
        case .purple: lang.purple
        case .blue: lang.blue
        }
    }
}

extension Font {
    static func bonbil(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .rounded)
    }
}

/// Warm background with a hint of the mascot color, in light and dark mode.
struct SoftBackground: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.mascotColor) private var color

    var body: some View {
        let dark = scheme == .dark
        ZStack {
            dark ? Color(red: 0.10, green: 0.09, blue: 0.12) : Color(red: 0.99, green: 0.98, blue: 0.97)
            LinearGradient(colors: [color.accent.opacity(dark ? 0.20 : 0.13), color.accent.opacity(dark ? 0.04 : 0.03)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

private struct CardModifier: ViewModifier {
    let padding: CGFloat
    let radius: CGFloat
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        content
            .padding(padding)
            .background(shape.fill(scheme == .dark ? Color.white.opacity(0.07) : .white)
                .shadow(color: .black.opacity(scheme == .dark ? 0 : 0.05), radius: 8, y: 3))
            .overlay(shape.strokeBorder(Color.primary.opacity(0.06)))
    }
}

extension View {
    func card(padding: CGFloat = 14, radius: CGFloat = 18) -> some View {
        modifier(CardModifier(padding: padding, radius: radius))
    }
}

/// Capsule button: `filled` for the main action, `soft` for other actions, `danger` for deleting.
struct PillButtonStyle: ButtonStyle {
    enum Kind { case filled, soft, danger }
    var kind = Kind.soft
    var size: ControlSize = .regular
    var wide = false

    @Environment(\.mascotColor) private var color
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        let large = size == .large, small = size == .small
        configuration.label
            .font(.bonbil(large ? 15 : small ? 12 : 13, .semibold))
            .lineLimit(1)
            .frame(maxWidth: wide ? .infinity : nil)
            .padding(.horizontal, large ? 22 : small ? 11 : 15)
            .padding(.vertical, large ? 11 : small ? 5 : 8)
            .foregroundStyle(kind == .filled ? .white : kind == .danger ? .red : .primary)
            .background(Capsule().fill(
                kind == .filled ? AnyShapeStyle(color.accent.gradient)
                    : AnyShapeStyle(kind == .danger ? Color.red.opacity(0.12) : Color.primary.opacity(0.08))))
            .contentShape(Capsule())
            .opacity(enabled ? configuration.isPressed ? 0.75 : 1 : 0.4)
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.spring(duration: 0.2), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static func pill(_ kind: PillButtonStyle.Kind = .soft, _ size: ControlSize = .regular, wide: Bool = false) -> PillButtonStyle {
        PillButtonStyle(kind: kind, size: size, wide: wide)
    }
}

/// Round icon button.
struct IconButton: View {
    let icon: String
    let label: String
    var filled = false
    var diameter: CGFloat = 30
    let action: () -> Void
    @Environment(\.mascotColor) private var color

    var body: some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: diameter * 0.42, weight: .bold))
                .foregroundStyle(filled ? Color.white : .primary.opacity(0.75))
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(filled ? AnyShapeStyle(color.accent.gradient) : AnyShapeStyle(Color.primary.opacity(0.08))))
                .contentShape(Circle())
        }
        .buttonStyle(.plain).help(label).accessibilityLabel(label)
    }
}

/// Choice that fills with color when selected.
struct Chip: View {
    let title: String
    var icon: String?
    let selected: Bool
    let action: () -> Void
    @Environment(\.mascotColor) private var color

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                if let icon { Image(systemName: icon) }
                Text(title).lineLimit(1).fixedSize()
            }
            .font(.bonbil(12.5, selected ? .semibold : .medium))
            .foregroundStyle(selected ? Color.white : .primary)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(Capsule().fill(selected ? AnyShapeStyle(color.accent.gradient) : AnyShapeStyle(Color.primary.opacity(0.07))))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// The group of a subscription, next to its name.
struct GroupTag: View {
    let name: String

    var body: some View {
        Text(name).font(.bonbil(10.5, .semibold)).lineLimit(1).foregroundStyle(.secondary)
            .padding(.horizontal, 7).padding(.vertical, 2)
            .background(Capsule().fill(Color.primary.opacity(0.07)))
    }
}

/// Layout that wraps to the next line when items do not fit, so it works in every language.
struct FlowLayout: Layout {
    var spacing: CGFloat = 7

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal.width ?? .infinity, subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, point) in zip(subviews, arrange(bounds.width, subviews).points) {
            view.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    private func arrange(_ width: CGFloat, _ subviews: Subviews) -> (size: CGSize, points: [CGPoint]) {
        var points: [CGPoint] = [], x: CGFloat = 0, y: CGFloat = 0, row: CGFloat = 0, widest: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if x > 0, x + size.width > width { x = 0; y += row + spacing; row = 0 }
            points.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            row = max(row, size.height)
            widest = max(widest, x - spacing)
        }
        return (CGSize(width: widest, height: y + row), points)
    }
}

/// Cards in equal columns. A wider window gets more columns instead of stretched cards.
struct CardGrid: Layout {
    var minimum: CGFloat = 250
    var spacing: CGFloat = 12

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width.map { $0.isFinite ? $0 : minimum } ?? minimum
        let rows = rowHeights(width, subviews)
        return CGSize(width: width, height: rows.reduce(0, +) + spacing * CGFloat(max(0, rows.count - 1)))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (columns, width) = columns(bounds.width)
        var y = bounds.minY
        for (row, height) in rowHeights(bounds.width, subviews).enumerated() {
            for index in row * columns..<min((row + 1) * columns, subviews.count) {
                let x = bounds.minX + CGFloat(index % columns) * (width + spacing)
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(width: width, height: nil))
            }
            y += height + spacing
        }
    }

    private func columns(_ width: CGFloat) -> (count: Int, width: CGFloat) {
        let count = max(1, Int((width + spacing) / (minimum + spacing)))
        return (count, max(0, (width - spacing * CGFloat(count - 1)) / CGFloat(count)))
    }

    private func rowHeights(_ width: CGFloat, _ subviews: Subviews) -> [CGFloat] {
        let (count, column) = columns(width)
        return stride(from: 0, to: subviews.count, by: count).map { start in
            subviews[start..<min(start + count, subviews.count)]
                .map { $0.sizeThatFits(ProposedViewSize(width: column, height: nil)).height }.max() ?? 0
        }
    }
}

/// Text field with rounded corners and a colored border when focused.
struct SoftField: View {
    let label: String
    let prompt: String
    @Binding var text: String
    var large = false
    var centered = false
    @FocusState private var focused: Bool
    @Environment(\.mascotColor) private var color

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 13, style: .continuous)
        TextField(label, text: $text, prompt: Text(prompt).foregroundColor(.secondary.opacity(0.55)))
            .textFieldStyle(.plain)
            .font(.bonbil(large ? 17 : 14, large ? .semibold : .regular))
            .multilineTextAlignment(centered ? .center : .leading)
            .focused($focused)
            .padding(.horizontal, 13).padding(.vertical, large ? 11 : 10)
            .background(shape.fill(Color.primary.opacity(0.055)))
            .overlay(shape.strokeBorder(focused ? color.accent : .primary.opacity(0.07), lineWidth: focused ? 2 : 1))
            .accessibilityLabel(label)
    }
}

/// First-letter badge; the same name always gets the same color.
struct Avatar: View {
    let name: String
    var size: CGFloat = 38

    private static let colors: [Color] = [.blue, .purple, .pink, .orange, .teal, .indigo, .green, .cyan]

    var body: some View {
        let hash = name.unicodeScalars.reduce(5381) { ($0 &* 33) ^ Int($1.value) }
        let color = Self.colors[abs(hash % Self.colors.count)]
        Text(name.first.map { String($0).uppercased() } ?? "?")
            .font(.bonbil(size * 0.45, .bold)).foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(RoundedRectangle(cornerRadius: size * 0.32, style: .continuous).fill(color.gradient))
            .accessibilityHidden(true)
    }
}
