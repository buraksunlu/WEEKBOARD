// Ana ekran: üstte hafta başlığı, gezinme ve "+ EKLE" (aralığa ekleme), altında haftanın tablosu.
// Tabloda gün başlıkları sabit durur; altındaki satırlar 7 gün boyunca hizalıdır ve birlikte kayar.

import SwiftUI

struct WeekView: View {
    /// Tablodaki her satırın yüksekliği. Bütün sütunlar bunu kullandığı için satırlar hizalı kalır.
    static let rowHeight: CGFloat = 34

    @EnvironmentObject private var model: PlanModel
    @State private var isShowingProjects = false
    @State private var isShowingAddRange = false

    var body: some View {
        VStack(spacing: 0) {
            header
            dayHeaderRow
            tableBody
        }
        .foregroundStyle(Theme.text)
        .background(Theme.background.ignoresSafeArea())
        .overlay(GrainOverlay().ignoresSafeArea())
        .sheet(isPresented: $isShowingProjects) {
            ProjectsSheet()
                .environmentObject(model)
        }
        .sheet(isPresented: $isShowingAddRange) {
            AddRangeSheet()
                .environmentObject(model)
        }
    }

    // MARK: - Tablo

    private var dayHeaderRow: some View {
        HStack(spacing: 0) {
            ForEach(Array(model.visibleDays.enumerated()), id: \.element) { index, day in
                if index > 0 { columnDivider }
                DayHeaderCell(day: day)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Pencereye sığan satır sayısını ölçer, sonra tabloyu kaydırılabilir alana koyar.
    private var tableBody: some View {
        GeometryReader { geometry in
            let minimumRows = TableLayout.minimumRows(availableHeight: geometry.size.height,
                                                      rowHeight: WeekView.rowHeight)
            ScrollView(.vertical) {
                tableColumns(rowCount: rowCount(minimumRows: minimumRows))
            }
            // Kaydırma çubuğu yer kaplarsa gövde sütunları başlıklardan daralır ve hiza bozulur.
            .scrollIndicators(.never)
        }
    }

    private func tableColumns(rowCount: Int) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(model.visibleDays.enumerated()), id: \.element) { index, day in
                if index > 0 { columnDivider }
                DayColumn(day: day, rowCount: rowCount)
            }
        }
    }

    private func rowCount(minimumRows: Int) -> Int {
        let taskCounts = model.visibleDays.map { day in model.tasks(on: day).count }
        return TableLayout.rowCount(taskCounts: taskCounts, minimumRows: minimumRows)
    }

    private var columnDivider: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(width: 1)
    }

    // MARK: - Üst bar

    private var header: some View {
        HStack(alignment: .bottom, spacing: 16) {
            weekTitle
            Spacer()
            activeProjectPicker
            weekNavigation
            jumpToDatePicker
            projectsButton
            addRangeButton
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 16)
    }

    private var weekTitle: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(Theme.uppercase(Days.weekTitle(startingFrom: model.visibleWeekStart)))
                .font(Theme.headline(size: 34))
            Text(Theme.uppercase("Weekboard · \(weekProgressText)"))
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Theme.dimText)
        }
    }

    /// Örnek: "12 işten 5 tanesi bitti".
    private var weekProgressText: String {
        let weekTasks = model.visibleDays.flatMap { day in model.tasks(on: day) }
        if weekTasks.isEmpty { return "Bu hafta henüz iş yok" }
        let doneCount = weekTasks.filter { task in task.isDone }.count
        return "\(weekTasks.count) işten \(doneCount) tanesi bitti"
    }

    private var activeProjectPicker: some View {
        Picker("Yeni işler:", selection: $model.activeProjectID) {
            Text("Projesiz").tag(UUID?.none)
            ForEach(model.plan.projects) { project in
                Text(project.name).tag(UUID?.some(project.id))
            }
        }
        .frame(width: 220)
        .help("Tablodaki 'İş ekle' satırından eklenen işler bu projeye bağlanır.")
    }

    private var weekNavigation: some View {
        HStack(spacing: 12) {
            Button { model.showWeek(offsetBy: -1) } label: { Image(systemName: "chevron.left") }
                .help("Önceki hafta")
            Button("BUGÜN") { model.showWeek(containing: Date()) }
            Button { model.showWeek(offsetBy: 1) } label: { Image(systemName: "chevron.right") }
                .help("Sonraki hafta")
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .foregroundStyle(Theme.accent)
    }

    /// Takvimden bir tarih seçince o haftaya atlar.
    private var jumpToDatePicker: some View {
        let selectedDate = Binding<Date>(
            get: { model.visibleWeekStart },
            set: { newDate in model.showWeek(containing: newDate) }
        )
        return DatePicker("", selection: selectedDate, displayedComponents: .date)
            .labelsHidden()
            .datePickerStyle(.field)
            .frame(width: 110)
            .environment(\.locale, Locale(identifier: "tr_TR"))
            .help("Tarihe git")
    }

    /// Bir projeyi ya da işi tarih aralığındaki günlere toplu ekleme sayfasını açar.
    private var addRangeButton: some View {
        Button {
            isShowingAddRange = true
        } label: {
            Label("EKLE", systemImage: "plus")
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.accent)
                .foregroundStyle(Theme.background)
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .keyboardShortcut("n", modifiers: .command)
        .help("Tarih aralığına ekle (⌘N)")
    }

    private var projectsButton: some View {
        Button {
            isShowingProjects = true
        } label: {
            Label("PROJELER", systemImage: "folder")
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .foregroundStyle(Theme.accent)
    }
}
