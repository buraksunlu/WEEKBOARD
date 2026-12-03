// Ekranda görünen tarih yazımının testleri (arayüz İngilizce).

import XCTest

final class DaysTests: XCTestCase {
    private func day(_ dayKey: String) -> Date {
        Days.date(fromKey: dayKey)!
    }

    func testWeekTitleWithinOneMonth() {
        XCTAssertEqual(Days.weekTitle(startingFrom: day("2026-12-07")), "Dec 7 – 13, 2026")
    }

    func testWeekTitleAcrossTwoMonths() {
        XCTAssertEqual(Days.weekTitle(startingFrom: day("2026-11-30")), "Nov 30 – Dec 6, 2026")
    }

    func testWeekdayAndDayNamesAreEnglish() {
        XCTAssertEqual(Days.shortWeekdayFormatter.string(from: day("2026-12-02")), "Wed")
        XCTAssertEqual(Days.dayAndMonthFormatter.string(from: day("2026-12-02")), "Dec 2")
    }

    func testWeekStillStartsOnMonday() {
        XCTAssertEqual(Days.key(for: Days.startOfWeek(containing: day("2026-12-06"))), "2026-11-30")
    }

    func testMonthGridCoversWholeWeeks() {
        // December 2026 starts on a Tuesday and ends on a Thursday.
        let gridDays = Days.monthGridDays(containing: day("2026-12-15"))
        XCTAssertEqual(gridDays.count, 35)
        XCTAssertEqual(Days.key(for: gridDays.first!), "2026-11-30")
        XCTAssertEqual(Days.key(for: gridDays.last!), "2027-01-03")
    }

    func testMonthGridCanHaveSixWeeks() {
        // August 2026 starts on a Saturday, so it needs six rows.
        let gridDays = Days.monthGridDays(containing: day("2026-08-10"))
        XCTAssertEqual(gridDays.count, 42)
        XCTAssertEqual(Days.key(for: gridDays.first!), "2026-07-27")
    }

    func testDaysOfMonthAndTitle() {
        let februaryDays = Days.daysOfMonth(containing: day("2026-02-20"))
        XCTAssertEqual(februaryDays.count, 28)
        XCTAssertEqual(Days.key(for: februaryDays.first!), "2026-02-01")
        XCTAssertEqual(Days.monthAndYearFormatter.string(from: day("2026-12-03")), "December 2026")
    }

    func testGoToDateFieldUsesTwoDigits() throws {
        XCTAssertEqual(day("2026-12-07").formatted(Days.zeroPaddedDateStyle), "12/07/2026")
        let typedDate = try Days.zeroPaddedDateStyle.parseStrategy.parse("1/5/2027")
        XCTAssertEqual(Days.key(for: typedDate), "2027-01-05")
    }

    func testUppercaseUsesEnglishRules() {
        // Türkçe kuralla "i" → "İ" olurdu; İngilizce arayüzde "I" olmalı.
        XCTAssertEqual(Theme.uppercase("this week"), "THIS WEEK")
    }
}
