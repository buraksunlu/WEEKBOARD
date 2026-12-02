// Tarih yardımcıları: gün anahtarı ("yyyy-MM-dd"), hafta hesabı ve Türkçe tarih yazımı.
// Hafta Pazartesi başlar.

import Foundation

enum Days {
    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "tr_TR")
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

    // MARK: - Türkçe yazım

    private static func makeFormatter(_ format: String) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.calendar = calendar
        formatter.dateFormat = format
        return formatter
    }

    static let shortWeekdayFormatter = makeFormatter("EEE")           // Pzt
    static let dayAndMonthFormatter = makeFormatter("d MMM")           // 2 Ara
    static let fullDateFormatter = makeFormatter("d MMMM yyyy")        // 2 Aralık 2026
    static let dayNumberFormatter = makeFormatter("d")                 // 2

    /// Örnek: "30 Kas – 6 Aralık 2026" ya da "1 – 7 Aralık 2026".
    static func weekTitle(startingFrom monday: Date) -> String {
        let sunday = addDays(6, to: monday)
        let mondayMonth = calendar.component(.month, from: monday)
        let sundayMonth = calendar.component(.month, from: sunday)

        let leftSide: String
        if mondayMonth == sundayMonth {
            leftSide = dayNumberFormatter.string(from: monday)
        } else {
            leftSide = dayAndMonthFormatter.string(from: monday)
        }
        return "\(leftSide) – \(fullDateFormatter.string(from: sunday))"
    }
}
