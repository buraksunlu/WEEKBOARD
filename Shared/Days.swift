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
