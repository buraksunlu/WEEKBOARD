// Tests for the language option: saving the choice, and texts and dates in Turkish.

import XCTest

final class LanguageTests: XCTestCase {
    // Other tests expect English, so every test here puts it back when it is done.
    override func tearDown() {
        AppLanguage.current = .english
        super.tearDown()
    }

    private func day(_ dayKey: String) -> Date {
        Days.date(fromKey: dayKey)!
    }

    private func makeTemporaryFolder() -> URL {
        FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    }

    // MARK: - Saving the choice

    func testLanguageIsEnglishWhenNothingIsSaved() {
        XCTAssertEqual(LanguageStorage.load(folder: makeTemporaryFolder()), .english)
    }

    func testSavedLanguageCanBeLoadedBack() {
        let folder = makeTemporaryFolder()
        LanguageStorage.save(.turkish, folder: folder)
        XCTAssertEqual(LanguageStorage.load(folder: folder), .turkish)
    }

    // MARK: - Turkish texts and dates

    func testTextsFollowTheChosenLanguage() {
        XCTAssertEqual(Texts.addTask, "Add task")
        AppLanguage.current = .turkish
        XCTAssertEqual(Texts.addTask, "İş ekle")
        XCTAssertEqual(Texts.tasksDone(doneCount: 5, totalCount: 12), "12 işin 5 tanesi bitti")
        XCTAssertEqual(Texts.willBeAdded(name: "TEZ", dayCount: 21), "TEZ → 21 güne eklenecek")
    }

    func testTurkishWeekTitles() {
        AppLanguage.current = .turkish
        XCTAssertEqual(Days.weekTitle(startingFrom: day("2026-12-07")), "7 – 13 Ara 2026")
        XCTAssertEqual(Days.weekTitle(startingFrom: day("2026-11-30")), "30 Kas – 6 Ara 2026")
    }

    func testTurkishDayAndMonthNames() {
        AppLanguage.current = .turkish
        XCTAssertEqual(Days.shortWeekdayFormatter.string(from: day("2026-12-02")), "Çar")
        XCTAssertEqual(Days.dayAndMonthFormatter.string(from: day("2026-12-02")), "2 Ara")
        XCTAssertEqual(Days.monthAndYearFormatter.string(from: day("2026-12-03")), "Aralık 2026")
        XCTAssertEqual(Days.shortWeekdayName(calendarWeekday: 2), "Pzt")
    }

    func testTurkishDateFieldAndUppercase() throws {
        AppLanguage.current = .turkish
        XCTAssertEqual(day("2026-12-07").formatted(Days.zeroPaddedDateStyle), "07.12.2026")
        let typedDate = try Days.zeroPaddedDateStyle.parseStrategy.parse("5.1.2027")
        XCTAssertEqual(Days.key(for: typedDate), "2027-01-05")
        // Turkish rule: "i" becomes "İ".
        XCTAssertEqual(Theme.uppercase("bitti"), "BİTTİ")
    }
}
