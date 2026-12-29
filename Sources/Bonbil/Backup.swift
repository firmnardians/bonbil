import AppKit
import SubscriptionCore
import UniformTypeIdentifiers

@MainActor
enum Backup {
    static func export(_ store: SubscriptionStore, _ lang: Language) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "Bonbil \(Day.today).json"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do { try store.exportData().write(to: url, options: .atomic) }
        catch { show(StoreProblem.saveFailed(error.localizedDescription).text(lang), lang) }
    }

    static func restore(_ store: SubscriptionStore, _ lang: Language) {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            let data = try Data(contentsOf: url)
            let count = try SubscriptionStore.decode(data).count
            if !store.subscriptions.isEmpty {
                let alert = NSAlert()
                alert.messageText = lang.replaceTitle
                alert.informativeText = lang.replaceBody(store.subscriptions.count, count)
                alert.addButton(withTitle: lang.replace)
                alert.addButton(withTitle: lang.cancel)
                guard alert.runModal() == .alertFirstButtonReturn else { return }
            }
            try store.restore(from: data)
        } catch {
            show((error as? StoreProblem)?.text(lang) ?? error.localizedDescription, lang)
        }
    }

    private static func show(_ text: String, _ lang: Language) {
        let alert = NSAlert()
        alert.messageText = lang.didNotWork
        alert.informativeText = text
        alert.runModal()
    }
}
