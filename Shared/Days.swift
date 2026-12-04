// Date helpers: the day key ("yyyy-MM-dd"), week and month math, and how dates are written
// on screen in the chosen language (English or Turkish). Weeks start on Monday.

import Foundation

enum Days {
    /// The interface language's locale: weekday and month names, date order, uppercasing and date fields use it.
    static var locale: Locale { AppLanguage.current.locale }

    // The calendar has no locale of its own: weeks start on Monday by firstWeekday,
    // and names come from the formatters below, which follow the chosen language.
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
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

    // MARK: - How dates are written on screen

    /// Creating a DateFormatter is slow and the table draws many dates, so each one is made once per language.
    private static var formatterCache: [String: DateFormatter] = [:]

    /// A formatter for the current language. The template only lists the fields;
    /// the language decides their order: "MMMd" gives "Dec 7" in English and "7 Ara" in Turkish.
    private static func formatter(template: String) -> DateFormatter {
        let cacheKey = "\(AppLanguage.current.rawValue) \(template)"
        if let cachedFormatter = formatterCache[cacheKey] { return cachedFormatter }

        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.setLocalizedDateFormatFromTemplate(template)
        formatterCache[cacheKey] = formatter
        return formatter
    }

    static var shortWeekdayFormatter: DateFormatter { formatter(template: "EEE") }     // Wed / Çar
    static var dayAndMonthFormatter: DateFormatter { formatter(template: "MMMd") }     // Dec 2 / 2 Ara
    static var dayNumberFormatter: DateFormatter { formatter(template: "d") }          // 2
    static var fullDateFormatter: DateFormatter { formatter(template: "yMMMd") }       // Dec 6, 2026 / 6 Ara 2026
    static var monthAndYearFormatter: DateFormatter { formatter(template: "MMMMy") }   // December 2026 / Aralık 2026

    /// Short weekday name from Calendar's weekday number (1 = Sunday … 7 = Saturday): "Mon" / "Pzt".
    static func shortWeekdayName(calendarWeekday: Int) -> String {
        shortWeekdayFormatter.shortWeekdaySymbols[calendarWeekday - 1]
    }

    /// Example: "12/07/2026" in English, "07.12.2026" in Turkish. Month and day always have two digits;
    /// it can also read what the user types, with or without the zeros.
    static var zeroPaddedDateStyle: Date.FormatStyle {
        Date.FormatStyle(locale: locale, calendar: calendar, timeZone: calendar.timeZone)
            .month(.twoDigits)
            .day(.twoDigits)
            .year()
    }

    /// The month is written only once when the whole week is in one month.
    /// English: "Dec 7 – 13, 2026" or "Nov 30 – Dec 6, 2026".
    /// Turkish: "7 – 13 Ara 2026" or "30 Kas – 6 Ara 2026".
    static func weekTitle(startingFrom monday: Date) -> String {
        let sunday = addDays(6, to: monday)
        let fullSunday = fullDateFormatter.string(from: sunday)
        if !isSameMonth(monday, sunday) {
            return "\(dayAndMonthFormatter.string(from: monday)) – \(fullSunday)"
        }

        switch AppLanguage.current {
        case .english:
            let sundayNumber = dayNumberFormatter.string(from: sunday)
            let year = calendar.component(.year, from: sunday)
            return "\(dayAndMonthFormatter.string(from: monday)) – \(sundayNumber), \(year)"
        case .turkish:
            return "\(dayNumberFormatter.string(from: monday)) – \(fullSunday)"
        }
    }
}
