// Planı diske JSON olarak yazar ve okur.
// Dosya ~/Library/Application Support/Weekboard/ içinde durur; uygulama ve widget aynı dosyayı görür.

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

    /// Neden App Group değil: imzasız (ad-hoc) derlemede macOS, widget'ın grup klasörünü okumasını engelliyor.
    /// Bunun yerine uygulama ve widget'a entitlements'ta yalnız bu klasör için özel izin verildi
    /// (temporary-exception.files.home-relative-path).
    static func sharedFolder(homeDirectory: String = realHomeDirectory()) -> URL {
        URL(fileURLWithPath: homeDirectory, isDirectory: true)
            .appendingPathComponent("Library/Application Support/Weekboard", isDirectory: true)
    }

    /// Kullanıcının gerçek ev klasörü.
    /// Neden getpwuid: sandbox içinde NSHomeDirectory() uygulamanın kendi kabını (Containers/…) döndürür.
    private static func realHomeDirectory() -> String {
        guard let userRecord = getpwuid(getuid()) else { return NSHomeDirectory() }
        return String(cString: userRecord.pointee.pw_dir)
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
