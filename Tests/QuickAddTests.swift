// Hızlı ekleme testleri: aralıktaki günlerin hesabı, tarih kısayolları, toplu ekleme ve öneriler.

import XCTest

final class QuickAddTests: XCTestCase {
    private func day(_ dayKey: String) -> Date {
        Days.date(fromKey: dayKey)!
    }

    private func keys(_ days: [Date]) -> [String] {
        days.map { day in Days.key(for: day) }
    }

    // MARK: - Aralıktaki günler

    func testWeekdaysOnlyBetweenWednesdayAndNextWednesday() {
        let days = Spread.days(from: day("2026-12-02"), through: day("2026-12-09"), weekdays: Spread.weekdaysOnly)
        XCTAssertEqual(keys(days), ["2026-12-02", "2026-12-03", "2026-12-04",
                                    "2026-12-07", "2026-12-08", "2026-12-09"])
    }

    func testEndBeforeStartGivesNoDays() {
        let days = Spread.days(from: day("2026-12-09"), through: day("2026-12-02"), weekdays: Spread.everyDay)
        XCTAssertTrue(days.isEmpty)
    }

    func testNoWeekdaySelectedGivesNoDays() {
        let days = Spread.days(from: day("2026-12-02"), through: day("2026-12-09"), weekdays: [])
        XCTAssertTrue(days.isEmpty)
    }

    // MARK: - Kısayollar

    func testThisWeekFromWednesday() {
        let range = DateRangeShortcut.thisWeek.range(today: day("2026-12-02"))
        XCTAssertEqual(Days.key(for: range.start), "2026-12-02")
        XCTAssertEqual(Days.key(for: range.end), "2026-12-06")
    }

    func testNextWeekFromWednesday() {
        let range = DateRangeShortcut.nextWeek.range(today: day("2026-12-02"))
        XCTAssertEqual(Days.key(for: range.start), "2026-12-07")
        XCTAssertEqual(Days.key(for: range.end), "2026-12-13")
    }

    func testTwoWeeksIsFourteenDays() {
        let range = DateRangeShortcut.twoWeeks.range(today: day("2026-12-02"))
        XCTAssertEqual(Days.key(for: range.end), "2026-12-15")
    }

    func testThisMonthEndsOnLastDay() {
        let range = DateRangeShortcut.thisMonth.range(today: day("2026-12-02"))
        XCTAssertEqual(Days.key(for: range.end), "2026-12-31")
    }

    func testNextMonthFromDecember31() {
        let range = DateRangeShortcut.nextMonth.range(today: day("2026-12-31"))
        XCTAssertEqual(Days.key(for: range.start), "2027-01-01")
        XCTAssertEqual(Days.key(for: range.end), "2027-01-31")
    }

    // MARK: - Gösterilen başlık

    func testProjectTaskShowsProjectName() {
        let project = Project(name: "TEZ", colorHex: "#E0662A")
        let task = PlanTask(title: "", dayKey: "2026-12-02", projectID: project.id)
        let plan = PlanData(projects: [project], tasks: [task])
        XCTAssertEqual(plan.displayTitle(for: task), "TEZ")
    }

    func testOrphanTaskShowsNoProject() {
        let task = PlanTask(title: "", dayKey: "2026-12-02", projectID: UUID())
        XCTAssertEqual(PlanData().displayTitle(for: task), "No project")
    }

    func testWrittenTitleWinsOverProjectName() {
        let project = Project(name: "TEZ", colorHex: "#E0662A")
        let task = PlanTask(title: "Eşleşme ekranı", dayKey: "2026-12-02", projectID: project.id)
        let plan = PlanData(projects: [project], tasks: [task])
        XCTAssertEqual(plan.displayTitle(for: task), "Eşleşme ekranı")
    }

    // MARK: - Toplu ekleme

    func testAddingSameProjectTwiceAddsNothingSecondTime() {
        let project = Project(name: "TEZ", colorHex: "#E0662A")
        var plan = PlanData(projects: [project], tasks: [])
        let days = [day("2026-12-02"), day("2026-12-03"), day("2026-12-04")]
        XCTAssertEqual(plan.addTask(title: "", projectID: project.id, onDays: days), 3)
        XCTAssertEqual(plan.addTask(title: "", projectID: project.id, onDays: days), 0)
        XCTAssertEqual(plan.tasks.count, 3)
    }

    func testRangeAddSharesOneSeries() {
        var plan = PlanData()
        plan.addTask(title: "Koşu", projectID: nil, onDays: [day("2026-12-02"), day("2026-12-04")])
        let seriesIDs = Set(plan.tasks.map { task in task.seriesID })
        XCTAssertEqual(seriesIDs.count, 1)
        XCTAssertNotNil(plan.tasks[0].seriesID)
    }

    func testSingleDayAddHasNoSeries() {
        var plan = PlanData()
        plan.addTask(title: "Market", projectID: nil, onDays: [day("2026-12-02")])
        XCTAssertNil(plan.tasks[0].seriesID)
    }

    func testEmptyTitleWithoutProjectAddsNothing() {
        var plan = PlanData()
        XCTAssertEqual(plan.addTask(title: "   ", projectID: nil, onDays: [day("2026-12-02")]), 0)
    }

    // MARK: - Öneriler

    func testRecentSuggestionsAreUniqueUndoneAndLimited() {
        var plan = PlanData()
        plan.tasks = [
            PlanTask(title: "Eski iş", dayKey: "2026-11-01"),
            PlanTask(title: "Logo", dayKey: "2026-12-01"),
            PlanTask(title: "Logo", dayKey: "2026-12-03"),
            PlanTask(title: "Bitmiş", dayKey: "2026-12-05", isDone: true),
            PlanTask(title: "", dayKey: "2026-12-06", projectID: UUID()),
            PlanTask(title: "Demo", dayKey: "2026-12-04"),
        ]
        let titles = plan.recentTaskSuggestions(limit: 2).map { task in task.title }
        XCTAssertEqual(titles, ["Demo", "Logo"])
    }
}
