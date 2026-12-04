// Hızlı ekleme mantığı: bir işi ya da projeyi birden çok güne eklemek, ekranda gösterilecek başlık
// ve gün hücresindeki "son işler" önerileri. Hem gün hücresi hem üst bardaki aralık ekranı bunu kullanır.

import Foundation

extension PlanData {
    /// Başlığı boş olan iş "projenin kendisi"dir; ekranda projenin adı görünür.
    /// Böylece proje adı değişince takvimdeki bütün kayıtlar da değişir.
    func displayTitle(for task: PlanTask) -> String {
        if !task.title.isEmpty { return task.title }
        return project(withID: task.projectID)?.name ?? Texts.noProject
    }

    /// İşi verilen günlerin her birine ekler ve eklenen sayısını döner.
    /// O gün aynı başlıklı ve aynı projeli bir iş zaten varsa o gün atlanır.
    /// Birden çok güne eklenenler ortak bir seri olur; sonradan topluca silinebilsinler diye.
    @discardableResult
    mutating func addTask(title: String, projectID: UUID?, onDays days: [Date]) -> Int {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanTitle.isEmpty && projectID == nil { return 0 }

        let daysToAdd = days.filter { day in
            !hasTask(title: cleanTitle, projectID: projectID, onDay: Days.key(for: day))
        }
        let seriesID: UUID? = daysToAdd.count > 1 ? UUID() : nil

        for day in daysToAdd {
            let dayKey = Days.key(for: day)
            let newTask = PlanTask(title: cleanTitle, dayKey: dayKey, projectID: projectID,
                                   seriesID: seriesID, sortOrder: nextSortOrder(onDay: dayKey))
            tasks.append(newTask)
        }
        return daysToAdd.count
    }

    private func hasTask(title: String, projectID: UUID?, onDay dayKey: String) -> Bool {
        tasks.contains { task in
            task.dayKey == dayKey && task.title == title && task.projectID == projectID
        }
    }

    /// Gün hücresinde önerilecek işler: başlığı yazılmış, bitmemiş, her başlıktan bir tane;
    /// en ileri günden geriye doğru, en fazla `limit` tane.
    func recentTaskSuggestions(limit: Int) -> [PlanTask] {
        let candidates = tasks.filter { task in !task.title.isEmpty && !task.isDone }
        let newestFirst = candidates.sorted { first, second in first.dayKey > second.dayKey }

        var seenTitles: Set<String> = []
        var suggestions: [PlanTask] = []
        for task in newestFirst {
            if seenTitles.contains(task.title) { continue }
            seenTitles.insert(task.title)
            suggestions.append(task)
            if suggestions.count == limit { break }
        }
        return suggestions
    }
}
