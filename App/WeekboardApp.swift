// Uygulamanın giriş noktası: pencereyi açar ve menüye hafta/ay gezinme kısayollarını ekler.

import SwiftUI

@main
struct WeekboardApp: App {
    @StateObject private var model = PlanModel()

    var body: some Scene {
        WindowGroup("Weekboard") {
            WeekView()
                .environmentObject(model)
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
            CommandMenu("Go") {
                Button("Week") { model.switchMode(to: .week) }
                    .keyboardShortcut("1", modifiers: .command)
                Button("Month") { model.switchMode(to: .month) }
                    .keyboardShortcut("2", modifiers: .command)
                Divider()
                Button("Previous") { model.showPrevious() }
                    .keyboardShortcut(.leftArrow, modifiers: .command)
                Button("Today") { model.showToday() }
                    .keyboardShortcut("t", modifiers: .command)
                Button("Next") { model.showNext() }
                    .keyboardShortcut(.rightArrow, modifiers: .command)
            }
        }
    }
}
