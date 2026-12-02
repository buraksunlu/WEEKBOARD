// "#5B8DEF" gibi renk kodlarını SwiftUI rengine çevirir; işin rengini projesinden bulur.

import SwiftUI

extension Color {
    init(hex: String) {
        let digits = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        var value: UInt64 = 0
        Scanner(string: digits).scanHexInt64(&value)
        let red = Double((value >> 16) & 0xFF) / 255
        let green = Double((value >> 8) & 0xFF) / 255
        let blue = Double(value & 0xFF) / 255
        self.init(red: red, green: green, blue: blue)
    }
}

extension PlanData {
    static let noProjectColorHex = "#8A7660"

    func color(for task: PlanTask) -> Color {
        let hex = project(withID: task.projectID)?.colorHex ?? PlanData.noProjectColorHex
        return Color(hex: hex)
    }
}
