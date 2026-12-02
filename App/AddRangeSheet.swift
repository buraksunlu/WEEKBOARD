// Üst bardaki "+ ADD" sayfası: bir projeyi ya da işi bir tarih aralığındaki seçili günlerin hepsine ekler.
// Üç soru sorar: WHAT? (proje, son iş ya da yeni ad), WHEN? (kısayol ya da iki tarih), WHICH DAYS?
// Altta kaç güne ekleneceği görünür; eklenenler tek seri olur.

import SwiftUI

struct AddRangeSheet: View {
    @EnvironmentObject private var model: PlanModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedProjectID: UUID?
    @State private var newTitle = ""
    @State private var startDate = DateRangeShortcut.thisWeek.range(today: Date()).start
    @State private var endDate = DateRangeShortcut.thisWeek.range(today: Date()).end
    @State private var selectedWeekdays: Set<Int> = Spread.everyDay

    /// Pazartesiden başlayan sıra; sayılar Calendar'ın hafta günü numaraları (1 = Pazar).
    private let weekdayOrder: [(number: Int, name: String)] = [
        (2, "Mon"), (3, "Tue"), (4, "Wed"), (5, "Thu"), (6, "Fri"), (7, "Sat"), (1, "Sun"),
    ]

    private var targetDays: [Date] {
        Spread.days(from: startDate, through: endDate, weekdays: selectedWeekdays)
    }

    private var hasSomethingToAdd: Bool {
        let titleIsWritten = !newTitle.trimmingCharacters(in: .whitespaces).isEmpty
        return selectedProjectID != nil || titleIsWritten
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text("ADD TO DATES")
                .font(Theme.headline(size: 26))
            whatSection
            whenSection
            whichDaysSection
            footer
        }
        .padding(24)
        .frame(width: 560)
        .foregroundStyle(Theme.text)
        .background(Theme.background)
    }

    // MARK: - NE?

    private var whatSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("What?")
            ChipFlow {
                ForEach(model.plan.projects) { project in
                    ThemeChip(title: project.name, color: Color(hex: project.colorHex),
                              isSelected: selectedProjectID == project.id) {
                        toggleProject(project.id)
                    }
                }
            }
            recentTaskChips
            TextField("", text: $newTitle,
                      prompt: Text("Task name (leave empty to add the project itself)").foregroundStyle(Theme.dimText))
                .textFieldStyle(.plain)
                .font(.system(size: 13))
                .padding(10)
                .overlay(Rectangle().strokeBorder(Theme.line, lineWidth: 1))
        }
    }

    /// Son işler: tıklayınca adı ve projesi forma dolar.
    @ViewBuilder
    private var recentTaskChips: some View {
        let recentTasks = model.plan.recentTaskSuggestions(limit: 5)
        if !recentTasks.isEmpty {
            ChipFlow {
                Text("RECENT")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(Theme.dimText)
                    .padding(.vertical, 8)
                ForEach(recentTasks) { task in
                    ThemeChip(title: task.title, color: model.plan.color(for: task),
                              isSelected: newTitle == task.title && selectedProjectID == task.projectID) {
                        newTitle = task.title
                        selectedProjectID = task.projectID
                    }
                }
            }
        }
    }

    /// Seçili projeye yeniden tıklamak seçimi kaldırır.
    private func toggleProject(_ projectID: UUID) {
        if selectedProjectID == projectID {
            selectedProjectID = nil
            return
        }
        selectedProjectID = projectID
    }

    // MARK: - NE ZAMAN?

    private var whenSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("When?")
            ChipFlow {
                ForEach(DateRangeShortcut.allCases) { shortcut in
                    ThemeChip(title: shortcut.title, color: nil, isSelected: isShortcutSelected(shortcut)) {
                        let range = shortcut.range(today: Date())
                        startDate = range.start
                        endDate = range.end
                    }
                }
            }
            HStack(spacing: 10) {
                DatePicker("", selection: $startDate, displayedComponents: .date)
                    .labelsHidden()
                Image(systemName: "arrow.right")
                    .foregroundStyle(Theme.dimText)
                DatePicker("", selection: $endDate, displayedComponents: .date)
                    .labelsHidden()
            }
            // Tarihler arayüzün dilinde görünsün (12/3/2026), sistemin dili ne olursa olsun.
            .environment(\.locale, Days.locale)
        }
    }

    /// Kısayol, tarih alanları tam onun aralığını gösteriyorsa seçili görünür.
    private func isShortcutSelected(_ shortcut: DateRangeShortcut) -> Bool {
        let range = shortcut.range(today: Date())
        return Days.key(for: range.start) == Days.key(for: startDate)
            && Days.key(for: range.end) == Days.key(for: endDate)
    }

    // MARK: - HANGİ GÜNLER?

    private var whichDaysSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Which days?")
            HStack(spacing: 6) {
                ThemeChip(title: "Every day", color: nil, isSelected: selectedWeekdays == Spread.everyDay) {
                    selectedWeekdays = Spread.everyDay
                }
                ThemeChip(title: "Weekdays", color: nil, isSelected: selectedWeekdays == Spread.weekdaysOnly) {
                    selectedWeekdays = Spread.weekdaysOnly
                }
            }
            HStack(spacing: 6) {
                ForEach(weekdayOrder, id: \.number) { weekday in
                    ThemeChip(title: weekday.name, color: nil,
                              isSelected: selectedWeekdays.contains(weekday.number)) {
                        toggleWeekday(weekday.number)
                    }
                }
            }
        }
    }

    private func toggleWeekday(_ weekday: Int) {
        if selectedWeekdays.contains(weekday) {
            selectedWeekdays.remove(weekday)
            return
        }
        selectedWeekdays.insert(weekday)
    }

    // MARK: - Alt kısım

    private var footer: some View {
        HStack {
            Text(summaryText)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(targetDays.isEmpty ? Theme.dimText : Theme.text)
            Spacer()
            Button("Cancel") { dismiss() }
                .keyboardShortcut(.cancelAction)
            Button("ADD") { addToDays() }
                .keyboardShortcut(.defaultAction)
                .disabled(!hasSomethingToAdd || targetDays.isEmpty)
        }
    }

    /// Örnek: "THESIS → will be added to 21 days".
    private var summaryText: String {
        if !hasSomethingToAdd { return "Pick a project or type a task name." }
        if targetDays.isEmpty { return "No days match your selection." }
        return "\(nameToAdd) → will be added to \(Days.dayCountText(targetDays.count))"
    }

    private var nameToAdd: String {
        let cleanTitle = newTitle.trimmingCharacters(in: .whitespaces)
        if !cleanTitle.isEmpty { return cleanTitle }
        return model.plan.project(withID: selectedProjectID)?.name ?? ""
    }

    private func addToDays() {
        model.addTask(title: newTitle, projectID: selectedProjectID, onDays: targetDays)
        dismiss()
    }

    // MARK: - Yardımcılar

    private func sectionTitle(_ title: String) -> some View {
        Text(Theme.uppercase(title))
            .font(.system(size: 11, weight: .bold))
            .tracking(1.5)
            .foregroundStyle(Theme.dimText)
    }
}

/// Çipleri soldan sağa dizer, satıra sığmayanı alt satıra geçirir (yazı akışı gibi).
/// Neden özel bir Layout: SwiftUI'de hazır "akan" dizilim yok; ızgara ise uzun adları kesiyordu.
private struct ChipFlow: Layout {
    let spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let positions = chipPositions(maxWidth: proposal.width ?? .infinity, subviews: subviews)
        return positions.totalSize
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let positions = chipPositions(maxWidth: bounds.width, subviews: subviews)
        for (subview, origin) in zip(subviews, positions.origins) {
            subview.place(at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y), proposal: .unspecified)
        }
    }

    /// Her çipin sol üst köşesini ve toplam boyutu hesaplar.
    private func chipPositions(maxWidth: CGFloat, subviews: Subviews) -> (origins: [CGPoint], totalSize: CGSize) {
        var origins: [CGPoint] = []
        var cursor = CGPoint.zero
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            let doesNotFit = cursor.x > 0 && cursor.x + size.width > maxWidth
            if doesNotFit {
                cursor = CGPoint(x: 0, y: cursor.y + rowHeight + spacing)
                rowHeight = 0
            }
            origins.append(cursor)
            cursor.x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, cursor.x - spacing)
        }
        return (origins, CGSize(width: widestRow, height: cursor.y + rowHeight))
    }
}

/// Temaya uygun seçim çipi: seçiliyse turuncu çerçeve ve hafif turuncu zemin.
/// `color` verilirse solunda proje renginde küçük bir kare durur.
private struct ThemeChip: View {
    let title: String
    let color: Color?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let color {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(color)
                        .frame(width: 8, height: 8)
                }
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Theme.accent.opacity(0.15) : Color.clear)
            .overlay(Rectangle().strokeBorder(isSelected ? Theme.accent : Theme.line, lineWidth: 1))
            .foregroundStyle(isSelected ? Theme.accent : Theme.text)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
