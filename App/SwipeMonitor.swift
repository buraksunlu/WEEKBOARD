// Listens for a two-finger sideways swipe on the trackpad and reports it as "next" or "previous".
// One swipe gesture counts once, so a long swipe does not skip many weeks.

import AppKit

final class SwipeMonitor {
    /// How far (in points) the fingers must travel sideways before the swipe counts.
    private static let distanceToTrigger: CGFloat = 60

    private var eventMonitor: Any?
    private var travelledSideways: CGFloat = 0
    private var hasTriggeredInThisGesture = false

    /// `onSwipe` gets `.next` for a swipe to the left and `.previous` for a swipe to the right,
    /// like pushing a page along with your fingers.
    func start(onSwipe: @escaping (WeekEdge) -> Void) {
        guard eventMonitor == nil else { return }
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            self?.handle(event, onSwipe: onSwipe)
            return event
        }
    }

    func stop() {
        if let eventMonitor {
            NSEvent.removeMonitor(eventMonitor)
        }
        eventMonitor = nil
    }

    private func handle(_ event: NSEvent, onSwipe: (WeekEdge) -> Void) {
        // A mouse wheel has no gesture phase; only the trackpad does. Momentum events are the
        // coasting after the fingers lift, which must not trigger a second change.
        if event.phase.isEmpty || !event.momentumPhase.isEmpty { return }

        if event.phase.contains(.began) {
            travelledSideways = 0
            hasTriggeredInThisGesture = false
        }
        if hasTriggeredInThisGesture { return }

        // Only count mostly-sideways movement, so scrolling the table up and down is not affected.
        if abs(event.scrollingDeltaX) <= abs(event.scrollingDeltaY) { return }

        // With "natural scrolling" the numbers follow the content; flip them to follow the fingers.
        let fingerMovement = event.isDirectionInvertedFromDevice ? event.scrollingDeltaX : -event.scrollingDeltaX
        travelledSideways += fingerMovement

        if travelledSideways <= -SwipeMonitor.distanceToTrigger {
            hasTriggeredInThisGesture = true
            onSwipe(.next)
        } else if travelledSideways >= SwipeMonitor.distanceToTrigger {
            hasTriggeredInThisGesture = true
            onSwipe(.previous)
        }
    }
}
