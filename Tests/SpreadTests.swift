// "Yay" özelliğinin ve temel iş işlemlerinin testleri.

import XCTest

final class SpreadTests: XCTestCase {
    // 2 Aralık 2026 bir Çarşamba.
    let wednesday = Days.date(fromKey: "2026-12-02")!

    private func planWithOneTask(onDay dayKey: String) -> (PlanData, UUID) {
        let task = PlanTask(title: "Logo", dayKey: dayKey)
        return (PlanData(projects: [], tasks: [task]), task.id)
    }

    func testRestOfWeekGoesUntilSunday() {
        let lastDay = SpreadPreset.restOfWeek.lastDay(startingFrom: wednesday)
        let days = Spread.targetDays(after: wednesday, pattern: .everyDay, through: lastDay)
        XCTAssertEqual(days.map { day in Days.key(for: day) },
                       ["2026-12-03", "2026-12-04", "2026-12-05", "2026-12-06"])
    }

    func testOneMonthEveryDayCoversThirtyDays() {
        let lastDay = SpreadPreset.oneMonthEveryDay.lastDay(startingFrom: wednesday)
        XCTAssertEqual(Days.key(for: lastDay), "2027-01-01")
        let days = Spread.targetDays(after: wednesday, pattern: .everyDay, through: lastDay)
        XCTAssertEqual(days.count, 30) // 3 Aralık … 1 Ocak
    }

    func testWeekdaysSkipSaturdayAndSunday() {
        let lastDay = Days.addDays(7, to: wednesday)
        let days = Spread.targetDays(after: wednesday, pattern: .weekdaysOnly, through: lastDay)
        XCTAssertEqual(days.map { day in Days.key(for: day) },
                       ["2026-12-03", "2026-12-04", "2026-12-07", "2026-12-08", "2026-12-09"])
    }

    func testOncePerWeekLandsOnSameWeekday() {
        let lastDay = SpreadPreset.oneMonthOncePerWeek.lastDay(startingFrom: wednesday)
        let days = Spread.targetDays(after: wednesday, pattern: .oncePerWeek, through: lastDay)
        XCTAssertEqual(days.map { day in Days.key(for: day) },
                       ["2026-12-09", "2026-12-16", "2026-12-23", "2026-12-30"])
    }

    func testSpreadCopiesTaskAndSharesSeries() {
        var (plan, taskID) = planWithOneTask(onDay: "2026-12-02")
        let added = plan.spreadTask(taskID: taskID, pattern: .everyDay, through: Days.addDays(3, to: wednesday))
        XCTAssertEqual(added, 3)
        XCTAssertEqual(plan.tasks.count, 4)
        let seriesIDs = Set(plan.tasks.map { task in task.seriesID })
        XCTAssertEqual(seriesIDs.count, 1)
        XCTAssertNotNil(seriesIDs.first!)
    }

    func testSpreadingTwiceDoesNotDuplicate() {
        var (plan, taskID) = planWithOneTask(onDay: "2026-12-02")
        let lastDay = Days.addDays(3, to: wednesday)
        plan.spreadTask(taskID: taskID, pattern: .everyDay, through: lastDay)
        let addedSecondTime = plan.spreadTask(taskID: taskID, pattern: .everyDay, through: lastDay)
        XCTAssertEqual(addedSecondTime, 0)
        XCTAssertEqual(plan.tasks.count, 4)
    }

    func testCopiesStartNotDone() {
        var (plan, taskID) = planWithOneTask(onDay: "2026-12-02")
        plan.toggleDone(taskID: taskID)
        plan.spreadTask(taskID: taskID, pattern: .everyDay, through: Days.addDays(1, to: wednesday))
        let copy = plan.tasks.first { task in task.id != taskID }!
        XCTAssertFalse(copy.isDone)
    }

    func testDeleteSeriesKeepsEarlierDays() {
        var (plan, taskID) = planWithOneTask(onDay: "2026-12-02")
        plan.spreadTask(taskID: taskID, pattern: .everyDay, through: Days.addDays(4, to: wednesday))
        let fridayTask = plan.tasks.first { task in task.dayKey == "2026-12-04" }!
        plan.deleteSeriesFromThisDayOn(taskID: fridayTask.id)
        XCTAssertEqual(plan.tasks.map { task in task.dayKey }.sorted(), ["2026-12-02", "2026-12-03"])
    }

    func testMoveTaskChangesDay() {
        var (plan, taskID) = planWithOneTask(onDay: "2026-12-02")
        plan.moveTask(taskID: taskID, toDay: "2026-12-05")
        XCTAssertEqual(plan.tasks[0].dayKey, "2026-12-05")
    }

    func testWeekStartsOnMonday() {
        XCTAssertEqual(Days.key(for: Days.startOfWeek(containing: wednesday)), "2026-11-30")
    }

    func testStorageRoundTrip() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let storage = PlanStorage(folder: folder)
        let (plan, _) = planWithOneTask(onDay: "2026-12-02")
        storage.save(plan)
        XCTAssertEqual(storage.load(), plan)
    }
}
