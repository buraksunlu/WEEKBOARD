// Tablonun bir günü: üstte sabit duran gün başlığı (DayHeaderCell), altında o günün satırları (DayColumn).
// Satırlar sırayla: işler, bir "İş ekle" satırı, sonra tabloyu dolduran boş çizgili satırlar.
// "İş ekle" satırındaki artı, projelerden ve son işlerden hazır seçim listesini açar.
// Başka günden sürüklenen iş bu sütuna bırakılınca bu güne taşınır.

import SwiftUI

struct DayHeaderCell: View {
    let day: Date

    @EnvironmentObject private var model: PlanModel

    private var isToday: Bool { Days.isToday(day) }

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            VStack(alignment: .leading, spacing: 1) {
                Text(Theme.uppercase(Days.shortWeekdayFormatter.string(from: day)))
                    .font(Theme.headline(size: 20))
                    .foregroundStyle(isToday ? Theme.accent : Theme.text)
                Text(Theme.uppercase(Days.dayAndMonthFormatter.string(from: day)))
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(1)
                    .foregroundStyle(Theme.dimText)
            }
            Spacer(minLength: 0)
            Text(progressText)
                .font(.system(size: 10, weight: .semibold).monospacedDigit())
                .foregroundStyle(Theme.dimText)
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .background(isToday ? Theme.todayBackground : Color.clear)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isToday ? Theme.accent : Theme.headerLine)
                .frame(height: 2)
        }
    }

    /// Örnek: "2/4" (4 işten 2'si bitti). İş yoksa boş.
    private var progressText: String {
        let tasksOfDay = model.tasks(on: day)
        if tasksOfDay.isEmpty { return "" }
        let doneCount = tasksOfDay.filter { task in task.isDone }.count
        return "\(doneCount)/\(tasksOfDay.count)"
    }
}

struct DayColumn: View {
    let day: Date
    /// Bütün sütunlar aynı sayıda satır çizer; WeekView bunu en kalabalık güne göre hesaplar.
    let rowCount: Int
    /// Set for the first and last column only: holding a dragged task near that edge changes the week.
    var edge: WeekEdge? = nil
    /// Tells WeekView whether a dragged task is being held at this column's outer edge.
    var onEdgeHoldChange: (Bool) -> Void = { _ in }

    @EnvironmentObject private var model: PlanModel
    @State private var newTaskTitle = ""
    @State private var isDropTargeted = false
    @State private var isHoldingAtEdge = false
    @State private var columnWidth: CGFloat = 0
    @State private var isShowingQuickPick = false

    private var isToday: Bool { Days.isToday(day) }

    var body: some View {
        let tasksOfDay = model.tasks(on: day)
        let emptyRowCount = max(rowCount - tasksOfDay.count - 1, 0)

        VStack(spacing: 0) {
            ForEach(tasksOfDay) { task in
                ruledRow(TaskRow(task: task))
            }
            ruledRow(quickAddField)
            ForEach(0..<emptyRowCount, id: \.self) { _ in
                ruledRow(Color.clear)
            }
        }
        .frame(maxWidth: .infinity)
        .background(isToday ? Theme.todayBackground : Color.clear)
        .overlay(dropBorder)
        .overlay(alignment: edge == .previous ? .leading : .trailing) { edgeHint }
        .onGeometryChange(for: CGFloat.self) { geometry in geometry.size.width } action: { width in
            columnWidth = width
        }
        .onDrop(of: [.plainText], delegate: dropDelegate)
    }

    private var dropDelegate: DayDropDelegate {
        DayDropDelegate(
            edge: edge,
            columnWidth: columnWidth,
            onTargetChange: { isTargeted in isDropTargeted = isTargeted },
            onEdgeHoldChange: { isHolding in
                // Only report real changes, because the pointer position updates many times a second.
                if isHolding == isHoldingAtEdge { return }
                isHoldingAtEdge = isHolding
                onEdgeHoldChange(isHolding)
            },
            onDropTaskIDs: { taskIDs in
                for taskID in taskIDs {
                    model.moveTask(taskID: taskID, to: day)
                }
            }
        )
    }

    /// An orange strip with an arrow at the edge while a dragged task is held there.
    @ViewBuilder
    private var edgeHint: some View {
        if isHoldingAtEdge {
            Rectangle()
                .fill(Theme.accent.opacity(0.25))
                .frame(width: DayDropDelegate.edgeZoneWidth)
                .overlay {
                    Image(systemName: edge == .previous ? "chevron.left" : "chevron.right")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundStyle(Theme.accent)
                }
                .allowsHitTesting(false)
        }
    }

    /// Bir satırın kalıbı: sabit yükseklik, iç boşluk ve altında ince çizgi.
    private func ruledRow(_ content: some View) -> some View {
        content
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: WeekView.rowHeight)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Theme.line)
                    .frame(height: 1)
            }
    }

    private var quickAddField: some View {
        HStack(spacing: 6) {
            quickPickButton
            TextField("", text: $newTaskTitle,
                      prompt: Text(Texts.addTask).foregroundStyle(Theme.dimText))
                .textFieldStyle(.plain)
                .onSubmit(addTask)
        }
        .font(.system(size: 12))
    }

    /// Artı: projelerden ve son işlerden hazır seçim listesini açar.
    private var quickPickButton: some View {
        Button {
            isShowingQuickPick = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(isShowingQuickPick ? Theme.accent : Theme.dimText)
                .frame(width: 16, height: 16)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(Texts.quickPickHelp)
        .popover(isPresented: $isShowingQuickPick, arrowEdge: .bottom) {
            QuickPickList(day: day) { isShowingQuickPick = false }
                .environmentObject(model)
                .preferredColorScheme(.dark)
        }
    }

    private func addTask() {
        model.addTask(title: newTaskTitle, on: day)
        newTaskTitle = ""
    }

    /// Sürüklenen iş bu sütunun üstündeyken turuncu çerçeve.
    private var dropBorder: some View {
        Rectangle()
            .strokeBorder(Theme.accent, lineWidth: 2)
            .opacity(isDropTargeted ? 1 : 0)
    }
}
