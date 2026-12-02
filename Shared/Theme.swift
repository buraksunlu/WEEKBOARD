// "Çöl gecesi" temasının renkleri ve başlık yazısı. Uygulama ve widget buradan okur;
// bir rengi değiştirmek için yalnız bu dosyaya dokunmak yeter.

import SwiftUI

enum Theme {
    /// Neredeyse siyah, koyu kahve zemin.
    static let background = Color(hex: "#15100C")
    /// Kum rengi ana yazı.
    static let text = Color(hex: "#E6D3B3")
    /// Tarih, ilerleme ve bitmiş işler için soluk yazı.
    static let dimText = Color(hex: "#8A7660")
    /// Yanık turuncu vurgu: bugün, düğmeler, bırakma hedefi.
    static let accent = Color(hex: "#E0662A")
    /// Tablo çizgileri.
    static let line = text.opacity(0.13)
    /// Gün başlıklarının altındaki kalın çizgi.
    static let headerLine = text.opacity(0.28)
    /// Bugünün sütununun zemini.
    static let todayBackground = accent.opacity(0.08)

    /// Büyük harfli, sıkışık ve çok kalın başlık yazısı.
    static func headline(size: CGFloat) -> Font {
        .system(size: size, weight: .heavy).width(.condensed)
    }

    /// Başlıklar büyük harf yazılır. Türkçe kuralıyla çevrilir ki "i" → "İ" olsun, "I" değil.
    static func uppercase(_ text: String) -> String {
        text.uppercased(with: Locale(identifier: "tr_TR"))
    }
}
