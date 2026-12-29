import SubscriptionCore
import SwiftUI

/// The Bonbil mascot. With `alive`, it floats slowly and blinks now and then.
struct BonbilView: View {
    let mood: Mood
    let size: CGFloat
    var alive = false

    @Environment(\.mascotColor) private var color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var blinking = false
    @ViewState private var floating = false

    var body: some View {
        let image = blinking && mood == .happy ? MascotImage.blink(color) : MascotImage.large(mood, color)
        Group {
            if let image { Image(nsImage: image).resizable().interpolation(.high) }
        }
        .frame(width: size, height: size)
        .offset(y: floating ? -size * 0.04 : 0)
        .accessibilityHidden(true)
        .task(id: alive) {
            guard alive, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) { floating = true }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(Double.random(in: 2.2...4.5)))
                guard !Task.isCancelled else { return }
                blinking = true
                try? await Task.sleep(for: .milliseconds(150))
                blinking = false
            }
        }
    }
}

/// Bonbil drops in from the top, bounces and blinks, then its name appears. Click to skip.
struct SplashView: View {
    let isFirstRun: Bool
    let done: () -> Void

    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewState private var landed = false
    @ViewState private var squashed = false
    @ViewState private var blinking = false
    @ViewState private var titled = false
    @ViewState private var finished = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 1, green: 0.965, blue: 0.90), Color(red: 1, green: 0.85, blue: 0.73)],
                           startPoint: .top, endPoint: .bottom)
            VStack(spacing: 14) {
                if let image = blinking ? MascotImage.blink(color) : MascotImage.large(.happy, color) {
                    Image(nsImage: image).resizable().interpolation(.high)
                        .frame(width: 190, height: 190)
                        .scaleEffect(x: squashed ? 1.14 : 1, y: squashed ? 0.82 : 1, anchor: .bottom)
                        .offset(y: landed || reduceMotion ? 0 : -460)
                        .opacity(landed ? 1 : reduceMotion ? 0 : 1)
                }
                VStack(spacing: 4) {
                    Text("Bonbil").font(.system(size: 38, weight: .bold, design: .rounded))
                    Text(lang.tagline).font(.bonbil(16)).opacity(0.7)
                }
                .foregroundStyle(Color(red: 0.23, green: 0.12, blue: 0.08))
                .opacity(titled ? 1 : 0)
                .offset(y: titled || reduceMotion ? 0 : 12)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: finish)
        .accessibilityAddTraits(.isButton)
        .task { await play() }
    }

    private func play() async {
        func pause(_ ms: Int) async { try? await Task.sleep(for: .milliseconds(ms)) }
        withAnimation(.easeIn(duration: 0.32)) { landed = true }
        await pause(320)
        if !reduceMotion {
            withAnimation(.easeOut(duration: 0.09)) { squashed = true }
            await pause(90)
        }
        withAnimation(.spring(duration: 0.45, bounce: 0.6)) { squashed = false }
        withAnimation(.easeOut(duration: 0.35)) { titled = true }
        await pause(450)
        blinking = true
        await pause(140)
        blinking = false
        await pause(isFirstRun ? 1500 : 500)
        guard !Task.isCancelled else { return }
        finish()
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        done()
    }
}
