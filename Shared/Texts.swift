// Every piece of interface text, in English and Turkish, grouped by screen.
// Each text returns the version for the chosen language (AppLanguage.current).

import Foundation

enum Texts {
    /// Returns the text in the chosen language.
    private static func choose(english: String, turkish: String) -> String {
        switch AppLanguage.current {
        case .english:
            return english
        case .turkish:
            return turkish
        }
    }

    // MARK: - Top bar

    static var weekMode: String { choose(english: "WEEK", turkish: "HAFTA") }
    static var monthMode: String { choose(english: "MONTH", turkish: "AY") }
    static var todayButton: String { choose(english: "TODAY", turkish: "BUGÜN") }
    static var viewingToday: String { choose(english: "You are viewing today", turkish: "Şu an bugünü görüyorsun") }
    static var backToToday: String { choose(english: "Back to today", turkish: "Bugüne dön") }
    static var previousWeek: String { choose(english: "Previous week", turkish: "Önceki hafta") }
    static var nextWeek: String { choose(english: "Next week", turkish: "Sonraki hafta") }
    static var previousMonth: String { choose(english: "Previous month", turkish: "Önceki ay") }
    static var nextMonth: String { choose(english: "Next month", turkish: "Sonraki ay") }
    static var goToDateHelp: String {
        choose(english: "Go to date: type MM/DD/YYYY and press Return",
               turkish: "Tarihe git: GG.AA.YYYY yazıp Return'e bas")
    }
    static var projectsButton: String { choose(english: "PROJECTS", turkish: "PROJELER") }
    static var addButton: String { choose(english: "ADD", turkish: "EKLE") }
    static var addRangeHelp: String { choose(english: "Add to a date range (⌘N)", turkish: "Tarih aralığına ekle (⌘N)") }
    static var noTasksThisWeek: String { choose(english: "No tasks this week yet", turkish: "Bu hafta henüz iş yok") }
    static var noTasksThisMonth: String { choose(english: "No tasks this month yet", turkish: "Bu ay henüz iş yok") }

    /// Example: "5 of 12 tasks done" / "12 işin 5 tanesi bitti".
    static func tasksDone(doneCount: Int, totalCount: Int) -> String {
        choose(english: "\(doneCount) of \(totalCount) tasks done",
               turkish: "\(totalCount) işin \(doneCount) tanesi bitti")
    }

    // MARK: - Week table and month calendar

    static var addTask: String { choose(english: "Add task", turkish: "İş ekle") }
    static var quickPickHelp: String {
        choose(english: "Pick from projects or recent tasks", turkish: "Projelerden ya da son işlerden seç")
    }
    static var openThisWeek: String { choose(english: "Open this week", turkish: "Bu haftayı aç") }

    /// Example: "+3 more" / "+3 iş daha".
    static func moreTasks(_ count: Int) -> String {
        choose(english: "+\(count) more", turkish: "+\(count) iş daha")
    }

    // MARK: - Task row and task editor

    static var noProject: String { choose(english: "No project", turkish: "Projesiz") }
    static var spreadOverDaysHelp: String {
        choose(english: "This task is spread over several days", turkish: "Bu iş birkaç güne yayılmış")
    }
    static var spread: String { choose(english: "Spread", turkish: "Yay") }
    static var delete: String { choose(english: "Delete", turkish: "Sil") }
    static var deleteSeries: String {
        choose(english: "Delete series from this day on", turkish: "Seriyi bu günden itibaren sil")
    }
    static var title: String { choose(english: "Title", turkish: "Başlık") }
    static var project: String { choose(english: "Project", turkish: "Proje") }
    static var doneToggle: String { choose(english: "Done", turkish: "Bitti") }
    static var notes: String { choose(english: "Notes", turkish: "Notlar") }
    static var until: String { choose(english: "until:", turkish: "bitiş:") }
    static var nothingToSpread: String {
        choose(english: "No new days to add — the task is already on them.",
               turkish: "Eklenecek yeni gün yok, iş zaten o günlerde.")
    }

    /// Example: "Added to 21 days." / "21 güne eklendi."
    static func addedToDays(_ count: Int) -> String {
        choose(english: "Added to \(dayCount(count)).", turkish: "\(count) güne eklendi.")
    }

    // MARK: - Add to dates sheet

    static var addToDatesTitle: String { choose(english: "ADD TO DATES", turkish: "TARİHLERE EKLE") }
    static var whatQuestion: String { choose(english: "What?", turkish: "Ne?") }
    static var whenQuestion: String { choose(english: "When?", turkish: "Ne zaman?") }
    static var whichDaysQuestion: String { choose(english: "Which days?", turkish: "Hangi günler?") }
    static var taskNamePrompt: String {
        choose(english: "Task name (leave empty to add the project itself)",
               turkish: "İş adı (projenin kendisini eklemek için boş bırak)")
    }
    static var recent: String { choose(english: "RECENT", turkish: "SON") }
    static var everyDay: String { choose(english: "Every day", turkish: "Her gün") }
    static var weekdays: String { choose(english: "Weekdays", turkish: "Hafta içi") }
    static var cancel: String { choose(english: "Cancel", turkish: "Vazgeç") }
    static var pickSomething: String {
        choose(english: "Pick a project or type a task name.", turkish: "Bir proje seç ya da iş adı yaz.")
    }
    static var noMatchingDays: String {
        choose(english: "No days match your selection.", turkish: "Seçimine uyan gün yok.")
    }

    /// Example: "THESIS → will be added to 21 days" / "THESIS → 21 güne eklenecek".
    static func willBeAdded(name: String, dayCount count: Int) -> String {
        choose(english: "\(name) → will be added to \(dayCount(count))",
               turkish: "\(name) → \(count) güne eklenecek")
    }

    // MARK: - Date range shortcuts and spread options

    static var thisWeek: String { choose(english: "This week", turkish: "Bu hafta") }
    static var nextWeekShortcut: String { choose(english: "Next week", turkish: "Gelecek hafta") }
    static var twoWeeks: String { choose(english: "2 weeks", turkish: "2 hafta") }
    static var thisMonth: String { choose(english: "This month", turkish: "Bu ay") }
    static var nextMonthShortcut: String { choose(english: "Next month", turkish: "Gelecek ay") }
    static var onceAWeek: String { choose(english: "Once a week", turkish: "Haftada bir") }
    static var restOfWeek: String { choose(english: "Rest of the week", turkish: "Haftanın geri kalanı") }
    static var oneMonthEveryDay: String { choose(english: "1 month · every day", turkish: "1 ay · her gün") }
    static var oneMonthWeekdays: String { choose(english: "1 month · weekdays", turkish: "1 ay · hafta içi") }
    static var oneMonthOnceAWeek: String { choose(english: "1 month · once a week", turkish: "1 ay · haftada bir") }

    // MARK: - Projects sheet and quick pick list

    static var projects: String { choose(english: "Projects", turkish: "Projeler") }
    static var addProject: String { choose(english: "Add project", turkish: "Proje ekle") }
    static var newProject: String { choose(english: "New project", turkish: "Yeni proje") }
    static var doneButton: String { choose(english: "Done", turkish: "Tamam") }
    static var projectName: String { choose(english: "Project name", turkish: "Proje adı") }
    static var deleteProjectHelp: String {
        choose(english: "Delete project (its tasks stay, without a project)",
               turkish: "Projeyi sil (işleri projesiz kalır)")
    }
    static var searchPrompt: String {
        choose(english: "Search or type a new task…", turkish: "Ara ya da yeni bir iş yaz…")
    }
    static var recentTasks: String { choose(english: "Recent tasks", turkish: "Son işler") }
    static var nothingYet: String {
        choose(english: "No projects or tasks yet.", turkish: "Henüz proje ya da iş yok.")
    }
    static var alreadyOnDay: String { choose(english: "Already on this day", turkish: "Bu günde zaten var") }
    static var addToThisDay: String { choose(english: "Add to this day", turkish: "Bu güne ekle") }

    /// Example: Press Enter to add "Gym". / "Gym" eklemek için Enter'a bas.
    static func pressEnterToAdd(_ typedText: String) -> String {
        choose(english: "Press Enter to add \"\(typedText)\".",
               turkish: "\"\(typedText)\" eklemek için Enter'a bas.")
    }

    // MARK: - Menu bar

    static var goMenu: String { choose(english: "Go", turkish: "Git") }
    static var weekMenuItem: String { choose(english: "Week", turkish: "Hafta") }
    static var monthMenuItem: String { choose(english: "Month", turkish: "Ay") }
    static var previousMenuItem: String { choose(english: "Previous", turkish: "Önceki") }
    static var todayMenuItem: String { choose(english: "Today", turkish: "Bugün") }
    static var nextMenuItem: String { choose(english: "Next", turkish: "Sonraki") }
    static var languageMenu: String { choose(english: "Language", turkish: "Dil") }

    // MARK: - Widget

    static var widgetDescription: String {
        choose(english: "This week's plan — tick tasks off right here.",
               turkish: "Bu haftanın planı; işleri buradan işaretle.")
    }

    /// Example: "3/12 done" / "3/12 bitti".
    static func widgetProgress(doneCount: Int, totalCount: Int) -> String {
        choose(english: "\(doneCount)/\(totalCount) done", turkish: "\(doneCount)/\(totalCount) bitti")
    }

    // MARK: - Shared pieces

    /// Example: "1 day", "21 days" / "1 gün", "21 gün".
    static func dayCount(_ count: Int) -> String {
        switch AppLanguage.current {
        case .english:
            if count == 1 { return "1 day" }
            return "\(count) days"
        case .turkish:
            return "\(count) gün"
        }
    }
}
