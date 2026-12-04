// Uygulamanın giriş noktası: pencereyi açar ve menüye hafta/ay gezinme kısayollarını ekler.

import SwiftUI

@main
struct WeekboardApp: App {
    @StateObject private var model = PlanModel()

    var body: some Scene {
        WindowGroup("Weekboard") {
            WeekView()
                .environmentObject(model)
                // Changing the language rebuilds the whole window, so every text and date is drawn again.
                .id(model.language)
                .frame(minWidth: 1050, minHeight: 600)
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
        // Başlık çubuğu gizli: koyu kahve zemin pencerenin en üstüne kadar uzansın.
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1280, height: 760)
        .commands {
            // Tek pencereli uygulama: "Yeni Pencere" (⌘N) kaldırılır, ⌘N "+ ADD" sayfasını açar.
            CommandGroup(replacing: .newItem) {}
            // Arrows and Today move by a week or a month, depending on the mode on screen.
            CommandMenu(Texts.goMenu) {
                Button(Texts.weekMenuItem) { model.switchMode(to: .week) }
                    .keyboardShortcut("1", modifiers: .command)
                Button(Texts.monthMenuItem) { model.switchMode(to: .month) }
                    .keyboardShortcut("2", modifiers: .command)
                Divider()
                Button(Texts.previousMenuItem) { model.showPrevious() }
                    .keyboardShortcut(.leftArrow, modifiers: .command)
                Button(Texts.todayMenuItem) { model.showToday() }
                    .keyboardShortcut("t", modifiers: .command)
                Button(Texts.nextMenuItem) { model.showNext() }
                    .keyboardShortcut(.rightArrow, modifiers: .command)
            }
            // The inline picker shows both languages as menu items, with a check next to the chosen one.
            CommandMenu(Texts.languageMenu) {
                Picker(Texts.languageMenu, selection: $model.language) {
                    ForEach(AppLanguage.allCases) { language in
                        Text(language.nativeName).tag(language)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
        }
    }
}
