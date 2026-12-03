// Tarih yardımcıları: gün anahtarı ("yyyy-MM-dd"), hafta hesabı ve ekrandaki (İngilizce) tarih yazımı.
// Hafta Pazartesi başlar.

import Foundation

enum Days {
    /// Arayüz İngilizce: gün ve ay adları, büyük harf kuralı ve tarih alanları bu dili kullanır.
    static let locale = Locale(identifier: "en_US")

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.firstWeekday = 2 // Pazartesi
        calendar.timeZone = .current
        return calendar
    }()

    static func key(for date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    static func date(fromKey dayKey: String) -> Date? {
        let numbers = dayKey.split(separator: "-").compactMap { part in Int(part) }
        guard numbers.count == 3 else { return nil }
        let parts = DateComponents(year: numbers[0], month: numbers[1], day: numbers[2])
        return calendar.date(from: parts)
    }

    static func addDays(_ count: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: count, to: date)!
    }

    static func startOfWeek(containing date: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)!.start
    }

    /// Verilen tarihin haftasındaki 7 gün, Pazartesi'den Pazar'a.
    static func weekDays(containing date: Date) -> [Date] {
        let monday = startOfWeek(containing: date)
        return (0..<7).map { offset in addDays(offset, to: monday) }
    }

    /// Verilen günden başlayarak art arda `count` gün (widget'ın "bugünden itibaren" görünümü için).
    static func upcomingDays(from date: Date, count: Int) -> [Date] {
        (0..<count).map { offset in addDays(offset, to: date) }
    }

    static func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    // MARK: - Month

    static func startOfMonth(containing date: Date) -> Date {
        calendar.dateInterval(of: .month, for: date)!.start
    }

    static func addMonths(_ count: Int, to date: Date) -> Date {
        calendar.date(byAdding: .month, value: count, to: date)!
    }

    static func isSameMonth(_ firstDate: Date, _ secondDate: Date) -> Bool {
        calendar.isDate(firstDate, equalTo: secondDate, toGranularity: .month)
    }

    /// Every day of the month that contains `date`, from the 1st to the last day.
    static func daysOfMonth(containing date: Date) -> [Date] {
        let firstDay = startOfMonth(containing: date)
        let dayCount = calendar.range(of: .day, in: .month, for: firstDay)!.count
        return (0..<dayCount).map { offset in addDays(offset, to: firstDay) }
    }

    /// The days a month calendar shows: whole Monday–Sunday weeks, from the week of the 1st
    /// to the week of the last day. So it also holds a few days of the previous and next month.
    static func monthGridDays(containing date: Date) -> [Date] {
        let monthDays = daysOfMonth(containing: date)
        let firstGridDay = startOfWeek(containing: monthDays.first!)
        let lastGridDay = addDays(6, to: startOfWeek(containing: monthDays.last!))

        var gridDays: [Date] = []
        var currentDay = firstGridDay
        while currentDay <= lastGridDay {
            gridDays.append(currentDay)
            currentDay = addDays(1, to: currentDay)
        }
        return gridDays
    }

    // MARK: - Ekrandaki yazım

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.dateFormat = format
        return formatter
    }

    static let shortWeekdayFormatter = makeFormatter("EEE")           // Wed
    static let dayAndMonthFormatter = makeFormatter("MMM d")           // Dec 2
    static let dayNumberFormatter = makeFormatter("d")                 // 2
    static let dayAndYearFormatter = makeFormatter("d, yyyy")          // 6, 2026
    static let fullDateFormatter = makeFormatter("MMM d, yyyy")        // Dec 6, 2026
    static let monthAndYearFormatter = makeFormatter("MMMM yyyy")      // December 2026

    /// Example: "12/07/2026". Month and day always have two digits; it can also read what the user types.
    static let zeroPaddedDateStyle = Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
        .month(.twoDigits)
        .day(.twoDigits)
        .year()

    /// Örnek: "1 day", "21 days".
    static func dayCountText(_ count: Int) -> String {
        if count == 1 { return "1 day" }
        return "\(count) days"
    }

    /// Örnek: "Nov 30 – Dec 6, 2026" ya da "Dec 7 – 13, 2026" (ay aynıysa ikinci kez yazılmaz).
    static func weekTitle(startingFrom monday: Date) -> String {
        let sunday = addDays(6, to: monday)
        let mondayMonth = calendar.component(.month, from: monday)
        let sundayMonth = calendar.component(.month, from: sunday)

        let rightSide: String
        if mondayMonth == sundayMonth {
            rightSide = dayAndYearFormatter.string(from: sunday)
        } else {
            rightSide = fullDateFormatter.string(from: sunday)
        }
        return "\(dayAndMonthFormatter.string(from: monday)) – \(rightSide)"
    }
}
