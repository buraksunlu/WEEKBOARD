// Uygulamanın beyni: planı bellekte tutar, ekranlar buradan okur ve buraya yazar.
// Her değişiklik kısa bir gecikmeyle diske kaydedilir ve widget yenilenir.
// Widget'ta tik atılınca dosya değişir; bunu fark edip planı yeniden yükler.

import Foundation
import SwiftUI
import WidgetKit

/// Which calendar the window shows: the week table or the month overview.
enum CalendarMode {
    case week
    case month
}

@MainActor
final class PlanModel: ObservableObject {
    @Published var plan: PlanData
    @Published var visibleWeekStart: Date
    @Published var visibleMonthStart: Date
    @Published var calendarMode: CalendarMode = .week
    /// The interface language. Picking another one saves it and redraws the app and the widget.
    @Published var language: AppLanguage {
        didSet { applyLanguage() }
    }

    private let storage = PlanStorage.shared
    private var lastKnownFileDate: Date?
    private var pendingSave: DispatchWorkItem?
    private var fileWatchTimer: Timer?

    init() {
        let loadedPlan = storage.load()
        plan = loadedPlan
        visibleWeekStart = Days.startOfWeek(containing: Date())
        visibleMonthStart = Days.startOfMonth(containing: Date())
        language = LanguageStorage.load()
        AppLanguage.current = language
        lastKnownFileDate = storage.lastModified()
        startWatchingFile()
    }

    var visibleDays: [Date] {
        Days.weekDays(containing: visibleWeekStart)
    }

    func tasks(on day: Date) -> [PlanTask] {
        plan.tasks(onDay: Days.key(for: day))
    }

    func task(withID taskID: UUID) -> PlanTask? {
        plan.tasks.first { task in task.id == taskID }
    }

    // MARK: - Hafta gezinme

    func showWeek(offsetBy weekCount: Int) {
        visibleWeekStart = Days.addDays(7 * weekCount, to: visibleWeekStart)
    }

    func showWeek(containing date: Date) {
        visibleWeekStart = Days.startOfWeek(containing: date)
    }

    // MARK: - Week / month navigation

    func showPrevious() {
        move(by: -1)
    }

    func showNext() {
        move(by: 1)
    }

    /// Moves one week or one month, depending on the current mode.
    private func move(by step: Int) {
        switch calendarMode {
        case .week:
            showWeek(offsetBy: step)
        case .month:
            visibleMonthStart = Days.addMonths(step, to: visibleMonthStart)
        }
    }

    /// Shows the given date in both modes, so switching mode later stays on the same date.
    func jump(to date: Date) {
        visibleWeekStart = Days.startOfWeek(containing: date)
        visibleMonthStart = Days.startOfMonth(containing: date)
    }

    func showToday() {
        jump(to: Date())
    }

    /// True when the week or month on screen contains today; the TODAY button dims then.
    var isShowingToday: Bool {
        switch calendarMode {
        case .week:
            return visibleWeekStart == Days.startOfWeek(containing: Date())
        case .month:
            return visibleMonthStart == Days.startOfMonth(containing: Date())
        }
    }

    func switchMode(to newMode: CalendarMode) {
        if newMode == calendarMode { return }
        switch newMode {
        case .month:
            // A week that spans two months belongs to the month of its Thursday,
            // because that month holds most of the week's days.
            let thursday = Days.addDays(3, to: visibleWeekStart)
            visibleMonthStart = Days.startOfMonth(containing: thursday)
        case .week:
            showWeek(containing: firstDayToShow(inMonthStarting: visibleMonthStart))
        }
        calendarMode = newMode
    }

    /// Clicking a day in the month calendar opens that day's week.
    func openWeek(containing day: Date) {
        showWeek(containing: day)
        calendarMode = .week
    }

    /// Going from a month back to the week table: today's week if today is in that month, otherwise its first week.
    private func firstDayToShow(inMonthStarting monthStart: Date) -> Date {
        let today = Date()
        if Days.isSameMonth(today, monthStart) { return today }
        return monthStart
    }

    // MARK: - İşler

    func addTask(title: String, on day: Date) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty { return }
        let dayKey = Days.key(for: day)
        let newTask = PlanTask(title: cleanTitle, dayKey: dayKey,
                               projectID: nil,
                               sortOrder: plan.nextSortOrder(onDay: dayKey))
        plan.tasks.append(newTask)
        saveSoon()
    }

    /// İşi ya da projeyi birden çok güne ekler (gün hücresindeki liste ve üst bardaki aralık ekranı).
    @discardableResult
    func addTask(title: String, projectID: UUID?, onDays days: [Date]) -> Int {
        let addedCount = plan.addTask(title: title, projectID: projectID, onDays: days)
        if addedCount > 0 { saveSoon() }
        return addedCount
    }

    func updateTask(_ editedTask: PlanTask) {
        guard let index = plan.tasks.firstIndex(where: { task in task.id == editedTask.id }) else { return }
        if plan.tasks[index] == editedTask { return }
        plan.tasks[index] = editedTask
        saveSoon()
    }

    func toggleDone(taskID: UUID) {
        plan.toggleDone(taskID: taskID)
        saveSoon()
    }

    func moveTask(taskID: UUID, to day: Date) {
        plan.moveTask(taskID: taskID, toDay: Days.key(for: day))
        saveSoon()
    }

    func deleteTask(taskID: UUID) {
        plan.deleteTask(taskID: taskID)
        saveSoon()
    }

    func deleteSeriesFromThisDayOn(taskID: UUID) {
        plan.deleteSeriesFromThisDayOn(taskID: taskID)
        saveSoon()
    }

    @discardableResult
    func spreadTask(taskID: UUID, pattern: SpreadPattern, through lastDay: Date) -> Int {
        let addedCount = plan.spreadTask(taskID: taskID, pattern: pattern, through: lastDay)
        saveSoon()
        return addedCount
    }

    @discardableResult
    func spreadTask(taskID: UUID, preset: SpreadPreset) -> Int {
        guard let task = task(withID: taskID), let startDay = Days.date(fromKey: task.dayKey) else { return 0 }
        let lastDay = preset.lastDay(startingFrom: startDay)
        return spreadTask(taskID: taskID, pattern: preset.pattern, through: lastDay)
    }

    // MARK: - Projeler

    func addProject() {
        let usedColorCount = plan.projects.count
        let colorHex = PlanData.colorPalette[usedColorCount % PlanData.colorPalette.count]
        plan.projects.append(Project(name: Texts.newProject, colorHex: colorHex))
        saveSoon()
    }

    func updateProject(_ editedProject: Project) {
        guard let index = plan.projects.firstIndex(where: { project in project.id == editedProject.id }) else { return }
        plan.projects[index] = editedProject
        saveSoon()
    }

    func deleteProject(projectID: UUID) {
        plan.deleteProject(projectID: projectID)
        saveSoon()
    }

    // MARK: - Language

    private func applyLanguage() {
        AppLanguage.current = language
        LanguageStorage.save(language)
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: - Kaydetme ve widget ile eşitleme

    /// Yazarken her harfte diske yazmamak için kaydı 0,4 sn erteler; arka arkaya gelen değişiklikler tek kayıt olur.
    private func saveSoon() {
        pendingSave?.cancel()
        let saveWork = DispatchWorkItem { [weak self] in
            self?.saveNow()
        }
        pendingSave = saveWork
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: saveWork)
    }

    private func saveNow() {
        pendingSave = nil
        storage.save(plan)
        lastKnownFileDate = storage.lastModified()
        WidgetCenter.shared.reloadAllTimelines()
    }

    /// Widget'tan gelen tikleri yakalamak için dosyanın değişme zamanını düzenli kontrol eder.
    private func startWatchingFile() {
        fileWatchTimer = Timer.scheduledTimer(withTimeInterval: 1.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.reloadIfFileChanged()
            }
        }
    }

    private func reloadIfFileChanged() {
        // Kaydedilmeyi bekleyen bir değişiklik varsa dosyadan yükleyip onu ezmeyelim.
        let hasUnsavedChanges = pendingSave != nil
        if hasUnsavedChanges { return }
        let currentFileDate = storage.lastModified()
        if currentFileDate == lastKnownFileDate { return }
        lastKnownFileDate = currentFileDate
        plan = storage.load()
    }
}
