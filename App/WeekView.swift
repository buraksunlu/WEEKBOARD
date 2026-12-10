// Ana ekran: üstte hafta başlığı, gezinme ve "+ ADD" (aralığa ekleme), altında haftanın tablosu.
// Tabloda gün başlıkları sabit durur; altındaki satırlar 7 gün boyunca hizalıdır ve birlikte kayar.
// In month mode the same top bar stays and the month calendar (MonthView) replaces the table.

import SwiftUI

struct WeekView: View {
    /// Tablodaki her satırın yüksekliği. Bütün sütunlar bunu kullandığı için satırlar hizalı kalır.
    static let rowHeight: CGFloat = 34

    @EnvironmentObject private var model: PlanModel
    @State private var isShowingProjects = false
    @State private var isShowingAddRange = false
    /// Flips weeks while a dragged task is held at the table's left or right edge.
    @State private var edgeHoldTimer = EdgeHoldTimer()
    /// Two-finger sideways swipe on the trackpad changes the week or month.
    @State private var swipeMonitor = SwipeMonitor()
    /// The side the new week slides in from: the right for "next", the left for "previous".
    @State private var slideInEdge: Edge = .trailing

    var body: some View {
        VStack(spacing: 0) {
            header
            // Giving the content a new id when the period changes makes SwiftUI slide the old one out
            // and the new one in. The container clips it so nothing slides over the top bar.
            ZStack {
                periodContent
                    .id(shownPeriodStart)
                    .transition(slideTransition)
            }
            .clipped()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.background.ignoresSafeArea())
        .overlay(GrainOverlay().ignoresSafeArea())
        .onAppear { swipeMonitor.start(onSwipe: handleSwipe) }
        .onDisappear { swipeMonitor.stop() }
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

    @ViewBuilder
    private var periodContent: some View {
        switch model.calendarMode {
        case .week:
            weekTable
        case .month:
            MonthView()
        }
    }

    private var shownPeriodStart: Date {
        switch model.calendarMode {
        case .week:
            return model.visibleWeekStart
        case .month:
            return model.visibleMonthStart
        }
    }

    private var slideTransition: AnyTransition {
        let leavingEdge: Edge = slideInEdge == .trailing ? .leading : .trailing
        return .asymmetric(insertion: .move(edge: slideInEdge), removal: .move(edge: leavingEdge))
    }

    /// Changes the period with a sliding animation (used by the swipe and the edge hold).
    private func navigate(_ direction: WeekEdge) {
        slideInEdge = direction == .next ? .trailing : .leading
        // Wait one run loop: the leaving view must see the new direction before the change happens.
        DispatchQueue.main.async {
            withAnimation(.easeInOut(duration: 0.3)) {
                switch direction {
                case .previous:
                    model.showPrevious()
                case .next:
                    model.showNext()
                }
            }
        }
    }

    private var weekTable: some View {
        VStack(spacing: 0) {
            dayHeaderRow
            tableBody
        }
        .overlay { todayColumnGlow }
    }

    /// Draws the glowing frame around today's whole column (header and rows), if today is in this week.
    private var todayColumnGlow: some View {
        GeometryReader { geometry in
            let dayCount = model.visibleDays.count
            if let todayIndex = model.visibleDays.firstIndex(where: { day in Days.isToday(day) }) {
                // Columns share the width equally, with a 1 pt divider between each pair.
                let dividerWidth = CGFloat(dayCount - 1)
                let columnWidth = (geometry.size.width - dividerWidth) / CGFloat(dayCount)
                TodayGlow()
                    .frame(width: columnWidth, height: geometry.size.height)
                    .offset(x: CGFloat(todayIndex) * (columnWidth + 1))
            }
        }
        .allowsHitTesting(false)
    }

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
                DayColumn(day: day, rowCount: rowCount,
                          edge: edge(ofColumn: index),
                          onEdgeHoldChange: { isHolding in
                              handleEdgeHold(isHolding, at: edge(ofColumn: index))
                          })
            }
        }
    }

    private func handleSwipe(_ direction: WeekEdge) {
        // Ignore swipes meant for a sheet that is open on top.
        if isShowingProjects || isShowingAddRange { return }
        navigate(direction)
    }

    private func edge(ofColumn index: Int) -> WeekEdge? {
        if index == 0 { return .previous }
        if index == model.visibleDays.count - 1 { return .next }
        return nil
    }

    private func handleEdgeHold(_ isHolding: Bool, at edge: WeekEdge?) {
        guard isHolding, let edge else {
            edgeHoldTimer.stop()
            return
        }
        edgeHoldTimer.start { navigate(edge) }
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
            modeSwitcher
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
            Text(Theme.uppercase(titleText))
                .font(Theme.headline(size: 34))
            Text(Theme.uppercase("Weekboard · \(progressText)"))
                .font(.system(size: 11, weight: .semibold))
                .tracking(1.5)
                .foregroundStyle(Theme.dimText)
        }
    }

    /// Example: "Nov 30 – Dec 6, 2026" in week mode, "December 2026" in month mode.
    private var titleText: String {
        switch model.calendarMode {
        case .week:
            return Days.weekTitle(startingFrom: model.visibleWeekStart)
        case .month:
            return Days.monthAndYearFormatter.string(from: model.visibleMonthStart)
        }
    }

    /// Example: "5 of 12 tasks done" for the week or month on screen.
    private var progressText: String {
        let shownTasks = shownDays.flatMap { day in model.tasks(on: day) }
        if shownTasks.isEmpty { return noTasksText }
        let doneCount = shownTasks.filter { task in task.isDone }.count
        return Texts.tasksDone(doneCount: doneCount, totalCount: shownTasks.count)
    }

    private var noTasksText: String {
        switch model.calendarMode {
        case .week:
            return Texts.noTasksThisWeek
        case .month:
            return Texts.noTasksThisMonth
        }
    }

    /// The days the progress counts: the week's 7 days, or only the month's own days (not the faded neighbours).
    private var shownDays: [Date] {
        switch model.calendarMode {
        case .week:
            return model.visibleDays
        case .month:
            return Days.daysOfMonth(containing: model.visibleMonthStart)
        }
    }

    private var previousHelp: String {
        switch model.calendarMode {
        case .week:
            return Texts.previousWeek
        case .month:
            return Texts.previousMonth
        }
    }

    private var nextHelp: String {
        switch model.calendarMode {
        case .week:
            return Texts.nextWeek
        case .month:
            return Texts.nextMonth
        }
    }

    /// WEEK | MONTH: the selected one is orange and underlined.
    private var modeSwitcher: some View {
        HStack(spacing: 12) {
            modeButton(title: Texts.weekMode, mode: .week)
            modeButton(title: Texts.monthMode, mode: .month)
        }
    }

    private func modeButton(title: String, mode: CalendarMode) -> some View {
        let isSelected = model.calendarMode == mode
        return Button(title) { model.switchMode(to: mode) }
            .buttonStyle(.plain)
            .font(.system(size: 12, weight: .heavy))
            .foregroundStyle(isSelected ? Theme.accent : Theme.dimText)
            .padding(.bottom, 3)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(Theme.accent)
                    .frame(height: 2)
                    .opacity(isSelected ? 1 : 0)
            }
    }

    private var weekNavigation: some View {
        HStack(spacing: 12) {
            Button { model.showPrevious() } label: { Image(systemName: "chevron.left") }
                .help(previousHelp)
            todayButton
            Button { model.showNext() } label: { Image(systemName: "chevron.right") }
                .help(nextHelp)
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .foregroundStyle(Theme.accent)
    }

    /// Dim and inactive while today is already on screen; orange once you move away, as a way back.
    private var todayButton: some View {
        Button(Texts.todayButton) { model.showToday() }
            .foregroundStyle(model.isShowingToday ? Theme.dimText.opacity(0.6) : Theme.accent)
            .disabled(model.isShowingToday)
            .help(model.isShowingToday ? Texts.viewingToday : Texts.backToToday)
    }

    /// Takvimden bir tarih seçince o haftaya atlar.
    private var jumpToDatePicker: some View {
        let selectedDate = Binding<Date>(
            get: { model.calendarMode == .week ? model.visibleWeekStart : model.visibleMonthStart },
            set: { newDate in model.jump(to: newDate) }
        )
        // A text field instead of DatePicker: DatePicker cannot take a custom format and writes "12/ 7/2026".
        return TextField("", value: selectedDate, format: Days.zeroPaddedDateStyle)
            .labelsHidden()
            .textFieldStyle(.roundedBorder)
            .multilineTextAlignment(.center)
            .frame(width: 110)
            .help(Texts.goToDateHelp)
    }

    /// Bir projeyi ya da işi tarih aralığındaki günlere toplu ekleme sayfasını açar.
    private var addRangeButton: some View {
        Button {
            isShowingAddRange = true
        } label: {
            Label(Texts.addButton, systemImage: "plus")
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Theme.accent)
                .foregroundStyle(Theme.background)
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .keyboardShortcut("n", modifiers: .command)
        .help(Texts.addRangeHelp)
    }

    private var projectsButton: some View {
        Button {
            isShowingProjects = true
        } label: {
            Label(Texts.projectsButton, systemImage: "folder")
        }
        .buttonStyle(.plain)
        .font(.system(size: 12, weight: .heavy))
        .foregroundStyle(Theme.accent)
    }
}
