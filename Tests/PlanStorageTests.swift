// Planın kaydedildiği yerin testleri: uygulama ve widget aynı klasörü kullanmalı.

import XCTest

final class PlanStorageTests: XCTestCase {
    func testSharedFolderIsInsideApplicationSupportOfRealHome() {
        let folder = PlanStorage.sharedFolder(homeDirectory: "/Users/example")
        XCTAssertEqual(folder.path, "/Users/example/Library/Application Support/Weekboard")
    }

    func testSavedPlanCanBeLoadedBack() {
        let temporaryFolder = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let storage = PlanStorage(folder: temporaryFolder)
        var plan = PlanData()
        plan.tasks = [PlanTask(title: "Launch", dayKey: "2026-12-03")]
        storage.save(plan)
        XCTAssertEqual(storage.load().tasks.map { task in task.title }, ["Launch"])
    }
}
