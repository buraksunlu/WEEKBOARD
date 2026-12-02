// Widget'taki onay kutusuna basınca çalışan eylem: işi "yapıldı / yapılmadı" yapar.
// Widget'lar kendi başına kod çalıştıramaz; tıklamalar bu tür AppIntent'ler üzerinden gelir.

import AppIntents
import Foundation

struct ToggleTaskIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle task"
    static var isDiscoverable: Bool = false

    @Parameter(title: "Task")
    var taskID: String

    init() {}

    init(taskID: String) {
        self.taskID = taskID
    }

    func perform() async throws -> some IntentResult {
        guard let parsedID = UUID(uuidString: taskID) else { return .result() }
        var plan = PlanStorage.shared.load()
        plan.toggleDone(taskID: parsedID)
        PlanStorage.shared.save(plan)
        return .result()
    }
}
