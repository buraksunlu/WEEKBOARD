// Lets a dragged task change weeks: hold it near the left or right edge of the table
// and the week flips after a short wait, then keeps flipping while you keep holding.

import SwiftUI
import UniformTypeIdentifiers

/// Which side of the table a column touches: the left one goes back a week, the right one forward.
enum WeekEdge {
    case previous
    case next
}

/// Runs an action after a first wait, then again and again until stopped.
/// It is a class so the owner can keep one timer alive across view redraws.
final class EdgeHoldTimer {
    private var repeatingTask: Task<Void, Never>?

    func start(action: @escaping @MainActor () -> Void) {
        // Already running: the drag is still being held, so do not start a second timer.
        guard repeatingTask == nil else { return }
        repeatingTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 700_000_000)
            while !Task.isCancelled {
                action()
                try? await Task.sleep(nanoseconds: 900_000_000)
            }
        }
    }

    func stop() {
        repeatingTask?.cancel()
        repeatingTask = nil
    }
}

/// Handles drops on one day column. Compared with plain `dropDestination` it also gets the
/// pointer position while dragging, which is what tells us the task is held near an edge.
struct DayDropDelegate: DropDelegate {
    /// How close to the table's edge (in points) counts as "held at the edge".
    static let edgeZoneWidth: CGFloat = 40

    let edge: WeekEdge?
    let columnWidth: CGFloat
    let onTargetChange: (Bool) -> Void
    let onEdgeHoldChange: (Bool) -> Void
    let onDropTaskIDs: ([UUID]) -> Void

    func validateDrop(info: DropInfo) -> Bool {
        info.hasItemsConforming(to: [.plainText])
    }

    func dropEntered(info: DropInfo) {
        onTargetChange(true)
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        onEdgeHoldChange(isNearEdge(info.location))
        return DropProposal(operation: .move)
    }

    func dropExited(info: DropInfo) {
        onTargetChange(false)
        onEdgeHoldChange(false)
    }

    func performDrop(info: DropInfo) -> Bool {
        onTargetChange(false)
        onEdgeHoldChange(false)

        let providers = info.itemProviders(for: [.plainText])
        for provider in providers {
            // The task id travels as plain text; loading it is asynchronous.
            _ = provider.loadObject(ofClass: NSString.self) { loadedText, _ in
                guard let text = loadedText as? String, let taskID = UUID(uuidString: text) else { return }
                DispatchQueue.main.async { onDropTaskIDs([taskID]) }
            }
        }
        return !providers.isEmpty
    }

    private func isNearEdge(_ location: CGPoint) -> Bool {
        switch edge {
        case .previous:
            return location.x < DayDropDelegate.edgeZoneWidth
        case .next:
            return location.x > columnWidth - DayDropDelegate.edgeZoneWidth
        case nil:
            return false
        }
    }
}
