import AppKit
import SubscriptionCore

enum MascotImage {
    static func menuBar(_ mood: Mood, _ color: Preferences.MascotColor) -> NSImage? {
        load("menubar-" + file(mood, color), points: 22)
    }

    static func large(_ mood: Mood, _ color: Preferences.MascotColor) -> NSImage? {
        load("mascot-" + file(mood, color), points: 128)
    }

    static func blink(_ color: Preferences.MascotColor) -> NSImage? {
        load("mascot-blink-\(color.rawValue)", points: 128)
    }

    /// Only the happy face follows the chosen color; the other three show the state of the bills.
    private static func file(_ mood: Mood, _ color: Preferences.MascotColor) -> String {
        mood == .happy ? "happy-\(color.rawValue)" : mood.rawValue
    }

    @MainActor private static var cache: [String: NSImage] = [:]

    private static func load(_ name: String, points: CGFloat) -> NSImage? {
        MainActor.assumeIsolated {
            if let image = cache[name] { return image }
            let image = NSImage(size: NSSize(width: points, height: points))
            for file in [name, name + "@2x"] {
                guard let url = url(file), let rep = NSImageRep(contentsOf: url) else { continue }
                rep.size = image.size
                image.addRepresentation(rep)
            }
            guard !image.representations.isEmpty else { return nil }
            cache[name] = image
            return image
        }
    }

    private static func url(_ name: String) -> URL? {
        if let url = Bundle.main.url(forResource: name, withExtension: "png", subdirectory: "Mascot") { return url }
        #if DEBUG
        // Tests have no .app bundle, so load from the project folder.
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../Resources/Mascot/\(name).png").standardizedFileURL
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
        #else
        return nil
        #endif
    }
}
