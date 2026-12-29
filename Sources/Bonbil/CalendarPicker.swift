import SubscriptionCore
import SwiftUI

/// Pemilih tanggal: pintasan sekali klik, plus kalender besar yang bisa dibuka.
struct DuePicker: View {
    @Binding var day: Day
    let today: Day
    private let onOpen: () -> Void
    @ViewState private var open: Bool
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    init(day: Binding<Day>, today: Day, open: Bool = false, onOpen: @escaping () -> Void = {}) {
        _day = day
        self.today = today
        self.onOpen = onOpen
        _open = ViewState(initialValue: open)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.spring(duration: 0.3)) { open.toggle() }
                if open { onOpen() }
            } label: {
                HStack(spacing: 11) {
                    Image(systemName: "calendar").font(.system(size: 17, weight: .semibold)).foregroundStyle(color.accent)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(Wording.longDate(day, lang)).font(.bonbil(14, .semibold))
                        Text(Wording.relative(day, today: today, lang)).font(.bonbil(12))
                            .foregroundStyle(day < today ? Color.red : .secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.down").font(.system(size: 11, weight: .bold)).foregroundStyle(.secondary)
                        .rotationEffect(.degrees(open ? 180 : 0))
                }
                .padding(.horizontal, 13).padding(.vertical, 9)
                .background(RoundedRectangle(cornerRadius: 13, style: .continuous).fill(Color.primary.opacity(0.055)))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain).help(lang.pickDate)

            if open {
                // Satu klik pada tanggal langsung memilih dan menutup kalender.
                CalendarGrid(day: Binding(get: { day }, set: { picked in
                    withAnimation(.spring(duration: 0.3)) { day = picked; open = false }
                }), today: today)
                .transition(.opacity)
            } else {
                let shortcuts = [(lang.today, today), (lang.tomorrow, today.adding(1, .day)),
                                 (lang.inDays(7), today.adding(7, .day)), (lang.inDays(30), today.adding(30, .day))]
                FlowLayout {
                    ForEach(shortcuts, id: \.0) { title, value in
                        Chip(title: title, selected: day == value) { day = value }
                    }
                }
            }
        }
    }
}

struct CalendarGrid: View {
    @Binding var day: Day
    let today: Day
    @ViewState private var shown: Day
    @Environment(\.lang) private var lang
    @Environment(\.mascotColor) private var color

    init(day: Binding<Day>, today: Day) {
        _day = day
        self.today = today
        _shown = ViewState(initialValue: day.wrappedValue)
    }

    var body: some View {
        let grid = MonthGrid(containing: shown, lang)
        VStack(spacing: 8) {
            HStack(spacing: 5) {
                IconButton(icon: "chevron.left.2", label: lang.previousYear, diameter: 28) { move(-12) }
                IconButton(icon: "chevron.left", label: lang.previousMonth, diameter: 28) { move(-1) }
                Text(Wording.month(grid.first, lang)).font(.bonbil(15, .bold)).frame(maxWidth: .infinity)
                IconButton(icon: "chevron.right", label: lang.nextMonth, diameter: 28) { move(1) }
                IconButton(icon: "chevron.right.2", label: lang.nextYear, diameter: 28) { move(12) }
            }
            HStack(spacing: 0) {
                ForEach(Array(grid.weekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol).font(.bonbil(11, .semibold)).foregroundStyle(.secondary).padding(.vertical, 3).frame(maxWidth: .infinity)
                }
            }
            VStack(spacing: 3) {
                ForEach(Array(stride(from: 0, to: grid.cells.count, by: 7)), id: \.self) { start in
                    HStack(spacing: 0) {
                        ForEach(start..<(start + 7), id: \.self) { index in
                            if index < grid.cells.count, let cell = grid.cells[index] {
                                button(cell)
                            } else {
                                Color.clear.frame(maxWidth: .infinity).frame(height: 34)
                            }
                        }
                    }
                }
            }
        }
        .card(padding: 12)
    }

    private func button(_ cell: Day) -> some View {
        let selected = cell == day
        return Button { day = cell } label: {
            Text("\(cell.day)")
                .font(.bonbil(14, selected || cell == today ? .bold : .medium))
                .foregroundStyle(selected ? Color.white : cell == today ? color.accent : cell < today ? .secondary : .primary)
                .frame(width: 34, height: 34)
                .background(Circle().fill(selected ? AnyShapeStyle(color.accent.gradient) : AnyShapeStyle(.clear)))
                .overlay(Circle().strokeBorder(color.accent.opacity(cell == today && !selected ? 0.6 : 0), lineWidth: 1.5))
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Wording.longDate(cell, lang))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func move(_ months: Int) {
        shown = Day(shown.year, shown.month, 1).adding(months, .month)
    }
}
