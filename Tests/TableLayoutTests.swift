// Tablo satır sayısı hesabının ve gren dokusunun testleri.

import XCTest

final class TableLayoutTests: XCTestCase {
    func testRowCountFillsScreenWhenWeekIsEmpty() {
        XCTAssertEqual(TableLayout.rowCount(taskCounts: [0, 0, 0, 0, 0, 0, 0], minimumRows: 14), 14)
    }

    func testRowCountGrowsPastScreenForBusyDay() {
        // En kalabalık gün 20 iş + 1 "İş ekle" satırı.
        XCTAssertEqual(TableLayout.rowCount(taskCounts: [2, 20, 0, 0, 0, 0, 0], minimumRows: 14), 21)
    }

    func testMinimumRowsIsAtLeastOne() {
        XCTAssertEqual(TableLayout.minimumRows(availableHeight: 10, rowHeight: 34), 1)
        XCTAssertEqual(TableLayout.minimumRows(availableHeight: 500, rowHeight: 34), 14)
    }

    func testWidgetShowsAllTasksWhenTheyFit() {
        XCTAssertEqual(TableLayout.visibleTaskCount(taskCount: 5, rowCount: 7), 5)
        XCTAssertEqual(TableLayout.visibleTaskCount(taskCount: 7, rowCount: 7), 7)
    }

    func testWidgetLeavesLastRowForMoreLabel() {
        XCTAssertEqual(TableLayout.visibleTaskCount(taskCount: 9, rowCount: 7), 6)
    }

    func testGrainIsSameEveryTimeAndInsideUnitSquare() {
        let firstDots = GrainPattern.dots(count: 200, seed: 42)
        let secondDots = GrainPattern.dots(count: 200, seed: 42)
        XCTAssertEqual(firstDots.count, 200)
        XCTAssertEqual(firstDots.map { dot in dot.x }, secondDots.map { dot in dot.x })
        XCTAssertTrue(firstDots.allSatisfy { dot in (0...1).contains(dot.x) && (0...1).contains(dot.y) })
    }

    func testUpcomingDaysStartFromGivenDay() {
        let wednesday = Days.date(fromKey: "2026-12-02")!
        let days = Days.upcomingDays(from: wednesday, count: 4)
        XCTAssertEqual(days.map { day in Days.key(for: day) },
                       ["2026-12-02", "2026-12-03", "2026-12-04", "2026-12-05"])
    }
}
