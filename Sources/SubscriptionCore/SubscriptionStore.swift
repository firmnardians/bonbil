import Combine
import Foundation

public enum StoreProblem: Error, Equatable {
    case unreadable(backup: String)
    case saveFailed(String)
    case invalidBackup

    public func text(_ lang: Language) -> String {
        switch self {
        case .unreadable(let file): lang.unreadable(file)
        case .saveFailed(let reason): lang.saveFailed(reason)
        case .invalidBackup: lang.invalidBackup
        }
    }
}

@MainActor
public final class SubscriptionStore: ObservableObject {
    @Published public private(set) var subscriptions: [Subscription] = []
    @Published public var today: Day
    @Published public private(set) var problem: StoreProblem?
    /// Keadaan sebelum pembayaran terakhir ditandai, untuk "Urungkan".
    @Published public private(set) var lastPaid: Subscription?

    public let fileURL: URL
    public var onChange: (() -> Void)?

    public init(directory: URL, today: Day = .today) {
        self.fileURL = directory.appendingPathComponent("subscriptions.json")
        self.today = today
        load()
    }

    public var sorted: [Subscription] {
        subscriptions.sorted { ($0.due, $0.name.lowercased()) < ($1.due, $1.name.lowercased()) }
    }

    public func items(in section: Section) -> [Subscription] {
        sorted.filter { Section(due: $0.due, today: today) == section }
    }

    public func save(_ sub: Subscription) {
        if let i = subscriptions.firstIndex(where: { $0.id == sub.id }) {
            subscriptions[i] = sub
        } else {
            subscriptions.append(sub)
        }
        lastPaid = nil
        persist()
    }

    public func delete(_ id: UUID) {
        subscriptions.removeAll { $0.id == id }
        lastPaid = nil
        persist()
    }

    /// `expectedDue` mencegah notifikasi lama menandai periode berikutnya sebagai lunas.
    public func markPaid(_ id: UUID, expectedDue: Day) {
        guard let i = subscriptions.firstIndex(where: { $0.id == id }), subscriptions[i].due == expectedDue else { return }
        lastPaid = subscriptions[i]
        subscriptions[i].markPaid()
        persist()
    }

    public func undoLastPaid() {
        guard let previous = lastPaid else { return }
        save(previous)
    }

    public func dismissUndo() { lastPaid = nil }

    public func exportData() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try encoder.encode(subscriptions)
    }

    public static func decode(_ data: Data) throws -> [Subscription] {
        guard let items = try? JSONDecoder().decode([Subscription].self, from: data),
              items.allSatisfy(\.isValid), Set(items.map(\.id)).count == items.count
        else { throw StoreProblem.invalidBackup }
        return items
    }

    /// Mengganti semua data dengan isi cadangan. Data sebelumnya disimpan dulu di folder yang sama.
    public func restore(from data: Data) throws {
        let items = try Self.decode(data)
        if !subscriptions.isEmpty {
            let previous = fileURL.deletingLastPathComponent()
                .appendingPathComponent("subscriptions-sebelum-impor-\(Int(Date().timeIntervalSince1970)).json")
            do { try exportData().write(to: previous, options: .atomic) }
            catch { throw StoreProblem.saveFailed(error.localizedDescription) }
        }
        subscriptions = items
        lastPaid = nil
        persist()
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return }
        do {
            subscriptions = try Self.decode(Data(contentsOf: fileURL))
        } catch {
            // Simpan salinan file yang tidak terbaca agar tidak tertimpa data kosong.
            let backup = fileURL.deletingLastPathComponent()
                .appendingPathComponent("subscriptions-rusak-\(Int(Date().timeIntervalSince1970)).json")
            try? FileManager.default.copyItem(at: fileURL, to: backup)
            problem = .unreadable(backup: backup.lastPathComponent)
        }
    }

    private func persist() {
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try exportData().write(to: fileURL, options: .atomic)
            problem = nil
        } catch {
            problem = .saveFailed(error.localizedDescription)
        }
        onChange?()
    }
}
