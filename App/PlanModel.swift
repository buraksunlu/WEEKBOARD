// Uygulamanın beyni: planı bellekte tutar, ekranlar buradan okur ve buraya yazar.
// Her değişiklik kısa bir gecikmeyle diske kaydedilir ve widget yenilenir.
// Widget'ta tik atılınca dosya değişir; bunu fark edip planı yeniden yükler.

import Foundation
import SwiftUI
import WidgetKit

@MainActor
final class PlanModel: ObservableObject {
    @Published var plan: PlanData
    @Published var visibleWeekStart: Date
    /// Hızlı eklemede ("İş ekle" kutusu) yeni işin bağlanacağı proje.
    @Published var activeProjectID: UUID?

    private let storage = PlanStorage.shared
    private var lastKnownFileDate: Date?
    private var pendingSave: DispatchWorkItem?
    private var fileWatchTimer: Timer?

    init() {
        let loadedPlan = storage.load()
        plan = loadedPlan
        visibleWeekStart = Days.startOfWeek(containing: Date())
        activeProjectID = loadedPlan.projects.first?.id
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

    // MARK: - İşler

    func addTask(title: String, on day: Date) {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty { return }
        let dayKey = Days.key(for: day)
        let newTask = PlanTask(title: cleanTitle, dayKey: dayKey,
                               projectID: activeProjectID,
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
        plan.projects.append(Project(name: "New project", colorHex: colorHex))
        saveSoon()
    }

    func updateProject(_ editedProject: Project) {
        guard let index = plan.projects.firstIndex(where: { project in project.id == editedProject.id }) else { return }
        plan.projects[index] = editedProject
        saveSoon()
    }

    func deleteProject(projectID: UUID) {
        plan.deleteProject(projectID: projectID)
        if activeProjectID == projectID {
            activeProjectID = plan.projects.first?.id
        }
        saveSoon()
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
