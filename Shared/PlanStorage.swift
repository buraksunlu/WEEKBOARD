// Planı diske JSON olarak yazar ve okur.
// Dosya App Group klasöründe durur; böylece uygulama ve widget aynı dosyayı görür.

import Foundation

final class PlanStorage {
    static let shared = PlanStorage()

    let fileURL: URL

    /// `folder` yalnız testlerde verilir; normalde ortak klasör kullanılır.
    init(folder: URL? = nil) {
        let chosenFolder = folder ?? PlanStorage.sharedFolder()
        try? FileManager.default.createDirectory(at: chosenFolder, withIntermediateDirectories: true)
        fileURL = chosenFolder.appendingPathComponent("plan.json")
    }

    /// Önce App Group klasörü denenir. Uygulama imzasızsa bu klasör yoktur;
    /// o zaman Application Support'a düşülür (bu durumda widget veriyi göremez).
    private static func sharedFolder() -> URL {
        let groupID = Bundle.main.object(forInfoDictionaryKey: "AppGroupID") as? String ?? ""
        let groupIDIsUsable = !groupID.isEmpty && !groupID.hasPrefix("$(")
        if groupIDIsUsable,
           let groupFolder = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            return groupFolder
        }
        let applicationSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return applicationSupport.appendingPathComponent("Weekboard", isDirectory: true)
    }

    func load() -> PlanData {
        guard let fileContents = try? Data(contentsOf: fileURL) else { return .starter }
        guard let plan = try? JSONDecoder().decode(PlanData.self, from: fileContents) else { return .starter }
        return plan
    }

    func save(_ plan: PlanData) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let fileContents = try? encoder.encode(plan) else { return }
        // .atomic: önce geçici dosyaya yazar, sonra yer değiştirir; widget yarım dosya okumaz.
        try? fileContents.write(to: fileURL, options: .atomic)
    }

    /// Uygulama, widget'ın dosyayı değiştirip değiştirmediğini bununla anlar.
    func lastModified() -> Date? {
        let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path)
        return attributes?[.modificationDate] as? Date
    }
}
