// "Yay" özelliği: bir işi tek tuşla ileriki günlere kopyalar.
// Hangi günlere kopyalanacağını kalıp (her gün / hafta içi / haftada bir) ve bitiş tarihi belirler.

import Foundation

enum SpreadPattern: String, CaseIterable, Identifiable {
    case everyDay
    case weekdaysOnly
    case oncePerWeek

    var id: String { rawValue }

    var title: String {
        switch self {
        case .everyDay: return Texts.everyDay
        case .weekdaysOnly: return Texts.weekdays
        case .oncePerWeek: return Texts.onceAWeek
        }
    }
}

/// Tek tuşluk hazır seçenekler.
enum SpreadPreset: String, CaseIterable, Identifiable {
    case restOfWeek
    case oneMonthEveryDay
    case oneMonthWeekdays
    case oneMonthOncePerWeek

    var id: String { rawValue }

    var title: String {
        switch self {
        case .restOfWeek: return Texts.restOfWeek
        case .oneMonthEveryDay: return Texts.oneMonthEveryDay
        case .oneMonthWeekdays: return Texts.oneMonthWeekdays
        case .oneMonthOncePerWeek: return Texts.oneMonthOnceAWeek
        }
    }

    var pattern: SpreadPattern {
        switch self {
        case .restOfWeek: return .everyDay
        case .oneMonthEveryDay: return .everyDay
        case .oneMonthWeekdays: return .weekdaysOnly
        case .oneMonthOncePerWeek: return .oncePerWeek
        }
    }

    /// Yaymanın son günü (dahil).
    func lastDay(startingFrom startDay: Date) -> Date {
        if self == .restOfWeek {
            let sundayOfThatWeek = Days.addDays(6, to: Days.startOfWeek(containing: startDay))
            return sundayOfThatWeek
        }
        let sameDayNextMonth = Days.calendar.date(byAdding: .month, value: 1, to: startDay)!
        return Days.addDays(-1, to: sameDayNextMonth)
    }
}

enum Spread {
    /// Hafta günleri Calendar numarasıyla: 1 = Pazar, 2 = Pazartesi … 7 = Cumartesi.
    static let everyDay: Set<Int> = [1, 2, 3, 4, 5, 6, 7]
    static let weekdaysOnly: Set<Int> = [2, 3, 4, 5, 6]

    /// Başlangıç ve bitiş DAHİL, seçili hafta günlerine denk gelen günler.
    /// Bitiş başlangıçtan önceyse ya da hiç gün seçilmemişse boş döner.
    static func days(from start: Date, through end: Date, weekdays: Set<Int>) -> [Date] {
        let calendar = Days.calendar
        let finalDay = calendar.startOfDay(for: end)
        var matchingDays: [Date] = []
        var currentDay = calendar.startOfDay(for: start)
        while currentDay <= finalDay {
            let weekday = calendar.component(.weekday, from: currentDay)
            if weekdays.contains(weekday) {
                matchingDays.append(currentDay)
            }
            currentDay = Days.addDays(1, to: currentDay)
        }
        return matchingDays
    }

    /// Başlangıç gününden SONRAKİ ve son gün dahil, kalıba uyan günleri döner.
    static func targetDays(after startDay: Date, pattern: SpreadPattern, through lastDay: Date) -> [Date] {
        let calendar = Days.calendar
        let firstDay = calendar.startOfDay(for: startDay)
        let finalDay = calendar.startOfDay(for: lastDay)

        var matchingDays: [Date] = []
        var currentDay = Days.addDays(1, to: firstDay)
        while currentDay <= finalDay {
            if dayMatches(currentDay, pattern: pattern, firstDay: firstDay) {
                matchingDays.append(currentDay)
            }
            currentDay = Days.addDays(1, to: currentDay)
        }
        return matchingDays
    }

    private static func dayMatches(_ day: Date, pattern: SpreadPattern, firstDay: Date) -> Bool {
        switch pattern {
        case .everyDay:
            return true
        case .weekdaysOnly:
            return !Days.calendar.isDateInWeekend(day)
        case .oncePerWeek:
            let daysSinceStart = Days.calendar.dateComponents([.day], from: firstDay, to: day).day ?? 0
            return daysSinceStart % 7 == 0
        }
    }
}

extension PlanData {
    /// İşi hedef günlere kopyalar. Serinin zaten bulunduğu günler atlanır.
    /// Eklenen kopya sayısını döner.
    @discardableResult
    mutating func spreadTask(taskID: UUID, pattern: SpreadPattern, through lastDay: Date) -> Int {
        guard let index = tasks.firstIndex(where: { task in task.id == taskID }) else { return 0 }
        guard let startDay = Days.date(fromKey: tasks[index].dayKey) else { return 0 }

        // Kaynak iş henüz bir serinin parçası değilse yeni seri başlat.
        let seriesID = tasks[index].seriesID ?? UUID()
        tasks[index].seriesID = seriesID
        let sourceTask = tasks[index]

        let daysAlreadyInSeries = Set(tasks.filter { task in task.seriesID == seriesID }.map { task in task.dayKey })
        let targetDays = Spread.targetDays(after: startDay, pattern: pattern, through: lastDay)

        var addedCount = 0
        for day in targetDays {
            let dayKey = Days.key(for: day)
            if daysAlreadyInSeries.contains(dayKey) { continue }
            tasks.append(copy(of: sourceTask, onDay: dayKey))
            addedCount += 1
        }
        return addedCount
    }

    private func copy(of sourceTask: PlanTask, onDay dayKey: String) -> PlanTask {
        PlanTask(
            title: sourceTask.title,
            note: sourceTask.note,
            dayKey: dayKey,
            projectID: sourceTask.projectID,
            isDone: false,
            seriesID: sourceTask.seriesID,
            sortOrder: nextSortOrder(onDay: dayKey)
        )
    }
}
