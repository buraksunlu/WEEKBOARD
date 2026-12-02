// Zeminin üstüne çok hafif bir gren (film tanesi) dokusu çizer.
// Noktalar sabit bir tohumdan üretilir; böylece doku her çizimde aynı kalır, titremez.

import SwiftUI

struct GrainDot {
    let x: Double
    let y: Double
    let opacity: Double
}

enum GrainPattern {
    /// `count` kadar nokta üretir; x ve y 0…1 arasındadır (çizerken alanın boyuyla çarpılır).
    static func dots(count: Int, seed: UInt64) -> [GrainDot] {
        var generator = RepeatableRandom(seed: seed)
        var dots: [GrainDot] = []
        for _ in 0..<count {
            let dot = GrainDot(x: generator.nextUnitValue(),
                               y: generator.nextUnitValue(),
                               opacity: generator.nextUnitValue())
            dots.append(dot)
        }
        return dots
    }
}

/// Basit "xorshift" sayı üreteci.
/// Neden: Swift'in kendi rastgele üreteci her açılışta farklı sayı verir; doku sabit olmalı.
private struct RepeatableRandom {
    private var state: UInt64

    init(seed: UInt64) {
        state = seed == 0 ? 1 : seed
    }

    /// 0 ile 1 arasında bir sayı.
    mutating func nextUnitValue() -> Double {
        state ^= state << 13
        state ^= state >> 7
        state ^= state << 17
        return Double(state % 10_000) / 9_999
    }
}

struct GrainOverlay: View {
    private static let dots = GrainPattern.dots(count: 1500, seed: 42)

    var body: some View {
        Canvas { context, size in
            for dot in GrainOverlay.dots {
                let point = CGRect(x: dot.x * size.width, y: dot.y * size.height, width: 1, height: 1)
                context.fill(Path(point), with: .color(Theme.text.opacity(dot.opacity * 0.12)))
            }
        }
        .allowsHitTesting(false)
    }
}
