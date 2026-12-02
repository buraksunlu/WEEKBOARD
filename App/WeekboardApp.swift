// Uygulamanın giriş noktası: pencereyi açar ve menüye hafta gezinme kısayollarını ekler.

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
            CommandMenu("Week") {
                Button("Previous week") { model.showWeek(offsetBy: -1) }
                    .keyboardShortcut(.leftArrow, modifiers: .command)
                Button("This week") { model.showWeek(containing: Date()) }
                    .keyboardShortcut("t", modifiers: .command)
                Button("Next week") { model.showWeek(offsetBy: 1) }
                    .keyboardShortcut(.rightArrow, modifiers: .command)
            }
        }
    }
}
