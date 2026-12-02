// İşin onay kutusu: proje renginde çerçeveli küçük kare; iş bitince içi dolar ve tik çıkar.
// Uygulamadaki satır ve widget aynı kutuyu kullanır, yalnız boyutları farklı.

import SwiftUI

struct TaskCheckbox: View {
    let isDone: Bool
    let color: Color
    let size: CGFloat

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 2)
                .fill(isDone ? color : Color.clear)
            RoundedRectangle(cornerRadius: 2)
                .strokeBorder(color, lineWidth: 1.5)
            if isDone {
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.6, weight: .black))
                    .foregroundStyle(Theme.background)
            }
        }
        .frame(width: size, height: size)
    }
}
