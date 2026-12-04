// Aralıkla ekleme ekranındaki tek tıklık tarih kısayolları ("This week", "Next month" gibi).
// Her kısayol bugüne göre bir başlangıç ve bitiş günü (ikisi de dahil) verir.

import Foundation

enum DateRangeShortcut: String, CaseIterable, Identifiable {
    case thisWeek
    case nextWeek
    case twoWeeks
    case thisMonth
    case nextMonth

    var id: String { rawValue }

    var title: String {
        switch self {
        case .thisWeek: return Texts.thisWeek
        case .nextWeek: return Texts.nextWeekShortcut
        case .twoWeeks: return Texts.twoWeeks
        case .thisMonth: return Texts.thisMonth
        case .nextMonth: return Texts.nextMonthShortcut
        }
    }

    func range(today: Date) -> (start: Date, end: Date) {
        let startOfToday = Days.calendar.startOfDay(for: today)
        switch self {
        case .thisWeek:
            return (startOfToday, sundayOfWeek(containing: startOfToday))
        case .nextWeek:
            let nextMonday = Days.addDays(7, to: Days.startOfWeek(containing: startOfToday))
            return (nextMonday, Days.addDays(6, to: nextMonday))
        case .twoWeeks:
            return (startOfToday, Days.addDays(13, to: startOfToday))
        case .thisMonth:
            return (startOfToday, lastDayOfMonth(containing: startOfToday))
        case .nextMonth:
            let firstOfNextMonth = Days.addDays(1, to: lastDayOfMonth(containing: startOfToday))
            return (firstOfNextMonth, lastDayOfMonth(containing: firstOfNextMonth))
        }
    }

    private func sundayOfWeek(containing day: Date) -> Date {
        Days.addDays(6, to: Days.startOfWeek(containing: day))
    }

    private func lastDayOfMonth(containing day: Date) -> Date {
        let monthInterval = Days.calendar.dateInterval(of: .month, for: day)!
        // Aralığın sonu bir sonraki ayın ilk anıdır; bir gün geri gelince ayın son günü olur.
        return Days.addDays(-1, to: monthInterval.end)
    }
}
