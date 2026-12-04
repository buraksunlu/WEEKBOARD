// The month calendar: the whole month as a grid (rows are weeks, columns are Mon…Sun), for an overview.
// Each day box lists its tasks with their project color; clicking a day opens that week's table.

import SwiftUI

struct MonthView: View {
    @EnvironmentObject private var model: PlanModel

    var body: some View {
        let gridDays = Days.monthGridDays(containing: model.visibleMonthStart)
        let weeks = splitIntoWeeks(gridDays)

        VStack(spacing: 0) {
            weekdayHeaderRow(firstWeek: weeks[0])
            GeometryReader { geometry in
                let dividerHeight = CGFloat(weeks.count - 1)
                let rowHeight = (geometry.size.height - dividerHeight) / CGFloat(weeks.count)
                VStack(spacing: 0) {
                    ForEach(Array(weeks.enumerated()), id: \.element) { index, week in
                        if index > 0 { horizontalDivider }
                        weekRow(week, rowHeight: rowHeight)
                    }
                }
            }
        }
    }

    private func splitIntoWeeks(_ days: [Date]) -> [[Date]] {
        var weeks: [[Date]] = []
        var startIndex = 0
        while startIndex < days.count {
            weeks.append(Array(days[startIndex..<startIndex + 7]))
            startIndex += 7
        }
        return weeks
    }

    private func weekdayHeaderRow(firstWeek: [Date]) -> some View {
        HStack(spacing: 0) {
            ForEach(firstWeek, id: \.self) { day in
                Text(Theme.uppercase(Days.shortWeekdayFormatter.string(from: day)))
                    .font(Theme.headline(size: 16))
                    .foregroundStyle(Theme.dimText)
                    .padding(.horizontal, 10)
                    .padding(.bottom, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Theme.headerLine)
                .frame(height: 2)
        }
    }

    private func weekRow(_ week: [Date], rowHeight: CGFloat) -> some View {
        let containsToday = week.contains { day in Days.isToday(day) }
        return HStack(spacing: 0) {
            ForEach(Array(week.enumerated()), id: \.element) { index, day in
                if index > 0 { verticalDivider }
                MonthDayCell(day: day,
                             isInVisibleMonth: Days.isSameMonth(day, model.visibleMonthStart),
                             height: rowHeight)
                    // Today's glow spills outside its box; drawing it last keeps neighbours from covering it.
                    .zIndex(Days.isToday(day) ? 1 : 0)
            }
        }
        .frame(height: rowHeight)
        .zIndex(containsToday ? 1 : 0)
    }

    private var horizontalDivider: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(height: 1)
    }

    private var verticalDivider: some View {
        Rectangle()
            .fill(Theme.line)
            .frame(width: 1)
    }
}

/// One day box of the month calendar: day number on top, then as many task lines as fit, then "+N more".
struct MonthDayCell: View {
    let day: Date
    /// Days of the previous or next month that fill the first and last week are drawn faded.
    let isInVisibleMonth: Bool
    let height: CGFloat

    @EnvironmentObject private var model: PlanModel

    static let taskLineHeight: CGFloat = 17
    private static let dayNumberHeight: CGFloat = 24
    private static let verticalPadding: CGFloat = 12

    private var isToday: Bool { Days.isToday(day) }

    var body: some View {
        let tasksOfDay = model.tasks(on: day)
        let visibleCount = visibleTaskCount(totalCount: tasksOfDay.count)
        let hiddenCount = tasksOfDay.count - visibleCount

        VStack(alignment: .leading, spacing: 0) {
            dayNumberRow(tasksOfDay: tasksOfDay)
            ForEach(tasksOfDay.prefix(visibleCount)) { task in
                MonthTaskLine(task: task)
            }
            if hiddenCount > 0 {
                Text(Texts.moreTasks(hiddenCount))
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Theme.dimText)
                    .frame(height: MonthDayCell.taskLineHeight)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, MonthDayCell.verticalPadding / 2)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .opacity(isInVisibleMonth ? 1 : 0.35)
        .background(isToday ? Theme.todayBackground : Color.clear)
        .overlay {
            if isToday { TodayGlow() }
        }
        .contentShape(Rectangle())
        .onTapGesture { model.openWeek(containing: day) }
        .help(Texts.openThisWeek)
    }

    /// How many task lines fit in the box. If not all of them fit, one line is kept for "+N more".
    private func visibleTaskCount(totalCount: Int) -> Int {
        let freeHeight = height - MonthDayCell.dayNumberHeight - MonthDayCell.verticalPadding
        let fittingLineCount = max(Int(freeHeight / MonthDayCell.taskLineHeight), 0)
        if totalCount <= fittingLineCount { return totalCount }
        return max(fittingLineCount - 1, 0)
    }

    private func dayNumberRow(tasksOfDay: [PlanTask]) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(dayNumberText)
                .font(Theme.headline(size: 17))
                .foregroundStyle(isToday ? Theme.accent : Theme.text)
            Spacer(minLength: 0)
            Text(progressText(tasksOfDay: tasksOfDay))
                .font(.system(size: 10, weight: .semibold).monospacedDigit())
                .foregroundStyle(Theme.dimText)
        }
        .frame(height: MonthDayCell.dayNumberHeight, alignment: .top)
    }

    /// The 1st of a month also shows the month name ("DEC 1"), like calendar apps do; other days only the number.
    private var dayNumberText: String {
        let dayNumber = Days.calendar.component(.day, from: day)
        if dayNumber == 1 {
            return Theme.uppercase(Days.dayAndMonthFormatter.string(from: day))
        }
        return Days.dayNumberFormatter.string(from: day)
    }

    /// Example: "2/4" (2 of 4 tasks done). Empty when the day has no tasks.
    private func progressText(tasksOfDay: [PlanTask]) -> String {
        if tasksOfDay.isEmpty { return "" }
        let doneCount = tasksOfDay.filter { task in task.isDone }.count
        return "\(doneCount)/\(tasksOfDay.count)"
    }
}

/// A task in a month box: a short bar in the project's color and the title on one line.
struct MonthTaskLine: View {
    let task: PlanTask

    @EnvironmentObject private var model: PlanModel

    var body: some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 1)
                .fill(model.plan.color(for: task))
                .frame(width: 3, height: 11)
                .opacity(task.isDone ? 0.5 : 1)
            Text(model.plan.displayTitle(for: task))
                .font(.system(size: 11, weight: .medium))
                .lineLimit(1)
                .truncationMode(.tail)
                .strikethrough(task.isDone)
                .foregroundStyle(task.isDone ? Theme.dimText : Theme.text)
        }
        .frame(height: MonthDayCell.taskLineHeight, alignment: .leading)
    }
}
