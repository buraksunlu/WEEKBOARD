// Uygulamanın veri modeli: projeler, işler ve hepsini tutan PlanData.
// Hem uygulama hem widget bu tipleri kullanır.

import Foundation

struct Project: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var name: String
    var colorHex: String
}

struct PlanTask: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var title: String
    var note: String = ""
    /// Gün, "yyyy-MM-dd" biçiminde metin olarak tutulur.
    /// Neden: Date saklasaydık saat dilimi değişince iş bir önceki/sonraki güne kayabilirdi.
    var dayKey: String
    var projectID: UUID?
    var isDone: Bool = false
    /// Aynı işin başka günlere yayılmış kopyaları aynı seri kimliğini taşır.
    var seriesID: UUID?
    /// Gün içindeki sıra; küçük olan üstte.
    var sortOrder: Double = 0
}

struct PlanData: Codable, Equatable {
    var projects: [Project] = []
    var tasks: [PlanTask] = []

    /// Projelere atanabilecek renkler: "Çöl gecesi" temasına uyan toprak tonları.
    static let colorPalette: [String] = [
        "#E0662A", "#C9A96E", "#9C6B4E", "#7D8A5A",
        "#B8452E", "#D9B44A", "#6E8A8C", "#A08A6A",
    ]

    /// İlk açılışta gelen boş plan: tek bir "General" proje.
    static var starter: PlanData {
        let generalProject = Project(name: "General", colorHex: colorPalette[0])
        return PlanData(projects: [generalProject], tasks: [])
    }

    func project(withID projectID: UUID?) -> Project? {
        guard let projectID else { return nil }
        return projects.first { project in project.id == projectID }
    }

    func tasks(onDay dayKey: String) -> [PlanTask] {
        let tasksOfDay = tasks.filter { task in task.dayKey == dayKey }
        return tasksOfDay.sorted { first, second in first.sortOrder < second.sortOrder }
    }

    /// O günün en altına eklenecek iş için sıra numarası.
    func nextSortOrder(onDay dayKey: String) -> Double {
        let ordersOfDay = tasks.filter { task in task.dayKey == dayKey }.map { task in task.sortOrder }
        guard let highestOrder = ordersOfDay.max() else { return 0 }
        return highestOrder + 1
    }
}

// MARK: - İş üzerinde değişiklikler

extension PlanData {
    mutating func toggleDone(taskID: UUID) {
        guard let index = tasks.firstIndex(where: { task in task.id == taskID }) else { return }
        tasks[index].isDone.toggle()
    }

    mutating func moveTask(taskID: UUID, toDay dayKey: String) {
        guard let index = tasks.firstIndex(where: { task in task.id == taskID }) else { return }
        if tasks[index].dayKey == dayKey { return }
        tasks[index].sortOrder = nextSortOrder(onDay: dayKey)
        tasks[index].dayKey = dayKey
    }

    mutating func deleteTask(taskID: UUID) {
        tasks.removeAll { task in task.id == taskID }
    }

    /// Seriden bu günü ve sonraki günlerdeki kopyaları siler; geçmiş günler kalır.
    mutating func deleteSeriesFromThisDayOn(taskID: UUID) {
        guard let selectedTask = tasks.first(where: { task in task.id == taskID }) else { return }
        guard let seriesID = selectedTask.seriesID else {
            deleteTask(taskID: taskID)
            return
        }
        tasks.removeAll { task in
            task.seriesID == seriesID && task.dayKey >= selectedTask.dayKey
        }
    }

    /// Projeyi siler; o projedeki işler silinmez, projesiz kalır.
    mutating func deleteProject(projectID: UUID) {
        projects.removeAll { project in project.id == projectID }
        for index in tasks.indices where tasks[index].projectID == projectID {
            tasks[index].projectID = nil
        }
    }
}
