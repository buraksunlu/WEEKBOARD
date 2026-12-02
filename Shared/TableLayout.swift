// Tablonun kaç satır çizeceğini hesaplar. Uygulama ve widget aynı kuralları kullanır;
// bütün sütunlar aynı sayıda satır çizdiği için satırlar günler arasında hizalı kalır.

import CoreGraphics

enum TableLayout {
    /// Ekranı dolduracak kadar satır; en kalabalık gün daha fazlasını istiyorsa o kadar.
    /// En kalabalık güne bir satır eklenir, çünkü işlerin altında "İş ekle" satırı durur.
    static func rowCount(taskCounts: [Int], minimumRows: Int) -> Int {
        let busiestDayTaskCount = taskCounts.max() ?? 0
        let rowsNeeded = busiestDayTaskCount + 1
        return max(rowsNeeded, minimumRows)
    }

    /// Verilen yüksekliğe tam sığan satır sayısı; en az 1.
    static func minimumRows(availableHeight: CGFloat, rowHeight: CGFloat) -> Int {
        let fittingRows = Int((availableHeight / rowHeight).rounded(.down))
        return max(fittingRows, 1)
    }

    /// Widget'ta bir günün kaç işi gösterilir.
    /// Hepsi sığmıyorsa son satır "+N" yazısına bırakılır.
    static func visibleTaskCount(taskCount: Int, rowCount: Int) -> Int {
        if taskCount <= rowCount { return taskCount }
        return rowCount - 1
    }
}
