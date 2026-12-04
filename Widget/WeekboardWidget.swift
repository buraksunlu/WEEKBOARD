// Masaüstü widget'ı: uygulamadaki "Çöl gecesi" tablosunun küçüğü. Ekstra büyük boyutta bu haftanın 7 gününü,
// büyükte bugünden itibaren 4, ortada 3 günü gösterir. Bir işe basınca iş tiklenir.
// Widget her gece yarısı ve uygulamada bir şey değiştiğinde yenilenir.

import SwiftUI
import WidgetKit

struct PlanEntry: TimelineEntry {
    let date: Date
    let plan: PlanData
}

struct PlanProvider: TimelineProvider {
    func placeholder(in context: Context) -> PlanEntry {
        PlanEntry(date: Date(), plan: .starter)
    }

    func getSnapshot(in context: Context, completion: @escaping (PlanEntry) -> Void) {
        AppLanguage.current = LanguageStorage.load()
        completion(PlanEntry(date: Date(), plan: PlanStorage.shared.load()))
    }

    /// Tek bir kayıt üretir; gün değişince "bugün" vurgusu kaysın diye gece yarısı tekrar ister.
    func getTimeline(in context: Context, completion: @escaping (Timeline<PlanEntry>) -> Void) {
        // The app reloads the widget when the language changes, so reading it here keeps them in step.
        AppLanguage.current = LanguageStorage.load()
        let entry = PlanEntry(date: Date(), plan: PlanStorage.shared.load())
        let nextMidnight = Days.calendar.startOfDay(for: Days.addDays(1, to: Date()))
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

@main
struct WeekboardWidget: Widget {
    /// Reads the language before the widget gallery shows the description below.
    init() {
        AppLanguage.current = LanguageStorage.load()
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WeekboardWidget", provider: PlanProvider()) { entry in
            WidgetRootView(entry: entry)
                .containerBackground(for: .widget) {
                    ZStack {
                        Theme.background
                        GrainOverlay()
                    }
                }
        }
        .configurationDisplayName("Weekboard")
        .description(Texts.widgetDescription)
        .supportedFamilies([.systemMedium, .systemLarge, .systemExtraLarge])
    }
}

// MARK: - Görünümler

struct WidgetRootView: View {
    let entry: PlanEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            WidgetHeader(entry: entry, days: shownDays)
            WidgetTable(days: shownDays, plan: entry.plan, rowHeight: rowHeight)
        }
        .foregroundStyle(Theme.text)
    }

    /// Tüm hafta yalnız ekstra büyüğe sığar. Büyükte 7 sütun ~45pt kalıp iş adları
    /// 2 harfe iniyordu; bu yüzden büyükte bugünden 4, ortada 3 gün gösterilir.
    private var shownDays: [Date] {
        switch family {
        case .systemMedium: return Days.upcomingDays(from: entry.date, count: 3)
        case .systemLarge: return Days.upcomingDays(from: entry.date, count: 4)
        default: return Days.weekDays(containing: entry.date)
        }
    }

    private var rowHeight: CGFloat {
        if family == .systemMedium { return 18 }
        return 20
    }
}

struct WidgetHeader: View {
    let entry: PlanEntry
    let days: [Date]

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text("WEEKBOARD")
                .font(Theme.headline(size: 15))
            Spacer()
            Text(Theme.uppercase(progressText))
                .font(.system(size: 9, weight: .semibold))
                .tracking(1)
                .foregroundStyle(Theme.dimText)
        }
    }

    private var progressText: String {
        let shownTasks = days.flatMap { day in entry.plan.tasks(onDay: Days.key(for: day)) }
        let doneCount = shownTasks.filter { task in task.isDone }.count
        return Texts.widgetProgress(doneCount: doneCount, totalCount: shownTasks.count)
    }
}

/// Gün başlıkları satırı ve altında, kalan yüksekliği dolduran çizgili satırlar.
struct WidgetTable: View {
    let days: [Date]
    let plan: PlanData
    let rowHeight: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(days.enumerated()), id: \.element) { index, day in
                    if index > 0 { columnDivider }
                    WidgetDayHeader(day: day)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            GeometryReader { geometry in
                let rowCount = TableLayout.minimumRows(availableHeight: geometry.size.height,
                                                       rowHeight: rowHeight)
                HStack(alignment: .top, spacing: 0) {
                    ForEach(Array(days.enumerated()), id: \.element) { index, day in
                        if index > 0 { columnDivider }
                        WidgetDayColumn(day: day, plan: plan, rowCount: rowCount, rowHeight: rowHeight)
                    }
                }
            }
        }
    }

    private var columnDivider: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(width: 1)
    }
}

struct WidgetDayHeader: View {
    let day: Date

    private var isToday: Bool { Days.isToday(day) }

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 3) {
            Text(Theme.uppercase(Days.shortWeekdayFormatter.string(from: day)))
                .font(Theme.headline(size: 12))
                .foregroundStyle(isToday ? Theme.accent : Theme.text)
            Text(Days.dayNumberFormatter.string(from: day))
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(Theme.dimText)
        }
        .padding(.horizontal, 4)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isToday ? Theme.todayBackground : Color.clear)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(isToday ? Theme.accent : Theme.headerLine)
                .frame(height: 1.5)
        }
    }
}

/// Bir günün satırları: sığan işler, sığmayanlar için "+N", sonra boş çizgili satırlar.
struct WidgetDayColumn: View {
    let day: Date
    let plan: PlanData
    let rowCount: Int
    let rowHeight: CGFloat

    private var isToday: Bool { Days.isToday(day) }

    var body: some View {
        let tasksOfDay = plan.tasks(onDay: Days.key(for: day))
        let visibleCount = TableLayout.visibleTaskCount(taskCount: tasksOfDay.count, rowCount: rowCount)
        let hiddenCount = tasksOfDay.count - visibleCount
        let moreLabelRowCount = hiddenCount > 0 ? 1 : 0
        let emptyRowCount = max(rowCount - visibleCount - moreLabelRowCount, 0)

        VStack(spacing: 0) {
            ForEach(tasksOfDay.prefix(visibleCount)) { task in
                ruledRow(WidgetTaskRow(task: task, title: plan.displayTitle(for: task), color: plan.color(for: task)))
            }
            if hiddenCount > 0 {
                ruledRow(Text("+\(hiddenCount)")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Theme.dimText))
            }
            ForEach(0..<emptyRowCount, id: \.self) { _ in
                ruledRow(Color.clear)
            }
        }
        .frame(maxWidth: .infinity)
        .background(isToday ? Theme.todayBackground : Color.clear)
    }

    /// Bir satırın kalıbı: sabit yükseklik ve altında ince çizgi.
    private func ruledRow(_ content: some View) -> some View {
        content
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: rowHeight)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Theme.line)
                    .frame(height: 1)
            }
    }
}

struct WidgetTaskRow: View {
    let task: PlanTask
    /// Ekranda görünen ad; projeden eklenen işte projenin adı.
    let title: String
    let color: Color

    var body: some View {
        // Button(intent:) widget'ta tıklanabilir alan oluşturur; basınca ToggleTaskIntent çalışır.
        Button(intent: ToggleTaskIntent(taskID: task.id.uuidString)) {
            HStack(spacing: 4) {
                TaskCheckbox(isDone: task.isDone, color: color, size: 8)
                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
                    .strikethrough(task.isDone)
                    .foregroundStyle(task.isDone ? Theme.dimText : Theme.text)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}
