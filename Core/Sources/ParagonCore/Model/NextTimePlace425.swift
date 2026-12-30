import Foundation

extension Note {
    /// Build 425: the last line that belongs to the task on `lineIndex` — the task itself, its
    /// small steps at every depth and what is indented under it (`taskBlockLines`). The line
    /// itself when it is no task, or stands alone.
    func lastLineOfBlock(ofTaskAt lineIndex: Int) -> Int {
        guard let task = tasks.first(where: { $0.lineIndex == lineIndex }),
              let last = taskBlockLines(for: task)?.max() else { return lineIndex }
        return max(last, lineIndex)
    }
}
