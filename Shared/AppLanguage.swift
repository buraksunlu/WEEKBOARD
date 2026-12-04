// The interface language (English or Turkish) and where the choice is saved.
// The choice lives in settings.json next to plan.json, so the widget can read it too.

import Foundation

enum AppLanguage: String, Codable, CaseIterable, Identifiable {
    case english = "en"
    case turkish = "tr"

    var id: String { rawValue }

    /// The language the interface uses right now. Texts and date helpers read it from here.
    /// The app sets it at launch and when the user picks another language; the widget sets it before drawing.
    static var current: AppLanguage = .english

    /// Weekday and month names, date order and uppercasing follow this locale.
    var locale: Locale {
        switch self {
        case .english:
            return Locale(identifier: "en_US")
        case .turkish:
            return Locale(identifier: "tr_TR")
        }
    }

    /// The name in the Language menu. Each language is written in itself, so it is easy to find.
    var nativeName: String {
        switch self {
        case .english:
            return "English"
        case .turkish:
            return "Türkçe"
        }
    }
}

enum LanguageStorage {
    /// Why a separate file and not a field in plan.json: changing the plan's format
    /// could make an older plan file unreadable, and the plan holds the user's real data.
    private struct SettingsFile: Codable {
        var language: AppLanguage
    }

    /// `folder` is only given in tests; normally the shared Weekboard folder is used.
    static func load(folder: URL = PlanStorage.sharedFolder()) -> AppLanguage {
        let fileURL = settingsFileURL(in: folder)
        guard let fileContents = try? Data(contentsOf: fileURL) else { return .english }
        guard let settings = try? JSONDecoder().decode(SettingsFile.self, from: fileContents) else { return .english }
        return settings.language
    }

    static func save(_ language: AppLanguage, folder: URL = PlanStorage.sharedFolder()) {
        let settings = SettingsFile(language: language)
        guard let fileContents = try? JSONEncoder().encode(settings) else { return }
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? fileContents.write(to: settingsFileURL(in: folder), options: .atomic)
    }

    private static func settingsFileURL(in folder: URL) -> URL {
        folder.appendingPathComponent("settings.json")
    }
}
