import AppKit
import SubscriptionCore

/// Two-line text for the menu bar. It is a template image, so its color follows a light or dark menu bar.
enum StatusImage {
    static let mascotSize: CGFloat = 22
    private static let mascotGap: CGFloat = 6

    /// The left side is left empty for the color mascot, which MascotView draws.
    static func make(_ columns: [StatusColumn]) -> NSImage {
        let value: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .semibold), .foregroundColor: NSColor.black]
        let label: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 8.5, weight: .medium), .foregroundColor: NSColor.black]
        let drawn = columns.map { column in
            let top = NSAttributedString(string: column.value, attributes: value)
            let bottom = NSAttributedString(string: column.label, attributes: label)
            return (top: top, bottom: bottom, width: ceil(max(top.size().width, bottom.size().width)))
        }
        let gap: CGFloat = 11
        let height: CGFloat = 22
        let left = columns.isEmpty ? mascotSize : mascotSize + mascotGap
        let width = left + drawn.reduce(0) { $0 + $1.width } + gap * CGFloat(max(0, drawn.count - 1))

        let image = NSImage(size: NSSize(width: width, height: height), flipped: false) { _ in
            var x = left
            for (i, column) in drawn.enumerated() {
                if i > 0 {
                    NSColor.black.withAlphaComponent(0.4).setFill()
                    NSRect(x: x + gap / 2 - 0.5, y: 2, width: 1, height: height - 4).fill()
                    x += gap
                }
                column.top.draw(at: NSPoint(x: x + (column.width - column.top.size().width) / 2, y: 8.5))
                column.bottom.draw(at: NSPoint(x: x + (column.width - column.bottom.size().width) / 2, y: 0))
                x += column.width
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}

/// The mascot on top of the menu bar button. Separate from the text, which must be a single-color template.
final class MascotView: NSImageView {
    private var leading: NSLayoutConstraint?

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func attach(to button: NSStatusBarButton) {
        translatesAutoresizingMaskIntoConstraints = false
        setAccessibilityElement(false)
        button.addSubview(self)
        let leading = centerXAnchor.constraint(equalTo: button.centerXAnchor)
        self.leading = leading
        NSLayoutConstraint.activate([
            leading,
            centerYAnchor.constraint(equalTo: button.centerYAnchor),
            widthAnchor.constraint(equalToConstant: StatusImage.mascotSize),
            heightAnchor.constraint(equalToConstant: StatusImage.mascotSize),
        ])
    }

    /// The button always centers its image, so the mascot is moved to the image's left edge.
    func update(_ mood: Mood, _ color: Preferences.MascotColor, titleWidth: CGFloat) {
        image = MascotImage.menuBar(mood, color)
        leading?.constant = (StatusImage.mascotSize - titleWidth) / 2
    }
}
