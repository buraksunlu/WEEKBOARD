// The glowing orange frame that marks today: around today's column in the week table
// and around today's box in the month calendar.

import SwiftUI

struct TodayGlow: View {
    var body: some View {
        Rectangle()
            .strokeBorder(Theme.accent, lineWidth: 2)
            // Two shadows: a tight bright one for the edge and a wide soft one for the glow.
            .shadow(color: Theme.accent.opacity(0.9), radius: 4)
            .shadow(color: Theme.accent.opacity(0.5), radius: 14)
            .allowsHitTesting(false)
    }
}
