import SubscriptionCore
import SwiftUI

/// Shown once after an update: what changed in this version.
struct WhatsNewView: View {
    let version: String
    let close: () -> Void
    @Environment(\.lang) private var lang

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                BonbilView(mood: .happy, size: 104, alive: true).enter(.hop)
                Text(lang.whatsNewTitle(version)).font(.bonbil(20, .bold)).multilineTextAlignment(.center).enter(.rise, 1)
            }
            VStack(alignment: .leading, spacing: 16) {
                ForEach(Array(lang.whatsNew(in: version).enumerated()), id: \.offset) { index, change in
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: change.icon).font(.system(size: 17, weight: .semibold)).foregroundStyle(.tint).frame(width: 26, height: 20)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(change.title).font(.bonbil(14, .semibold))
                            Text(change.detail).font(.bonbil(13)).foregroundStyle(.secondary)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                    .enter(.rise, index + 2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading).card(padding: 16)
            Button(lang.gotIt, action: close).buttonStyle(.pill(.filled, .large)).keyboardShortcut(.defaultAction)
        }
        .padding(24)
        .frame(width: 380)
        .background(SoftBackground())
        .pageEntrance()
    }
}
