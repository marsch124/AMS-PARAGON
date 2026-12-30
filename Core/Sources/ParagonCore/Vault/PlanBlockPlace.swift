import Foundation

/// Build 425: where a plan block stands **now**.
///
/// A sheet or a drag starts from the plan as it was drawn. Until it is saved the other device
/// may have added or taken out an earlier block, and the number the block had then belongs to
/// another one. So the block is found by its own words and times; the number only chooses
/// between two blocks that are the same.
public extension Array where Element == PlanBlock {
    /// The place of `block` in this plan, or nil when it is no longer there as it was.
    func place(of block: PlanBlock) -> Int? {
        indices.filter { self[$0].start == block.start && self[$0].end == block.end && self[$0].title == block.title }
            .min { abs($0 - block.index) < abs($1 - block.index) }
    }

    /// The plan with `previous` changed into `block`; nil when `previous` is no longer there.
    func changing(_ previous: PlanBlock, to block: PlanBlock) -> [PlanBlock]? {
        guard let at = place(of: previous) else { return nil }
        var result = self
        result[at] = block
        return result
    }

    /// The plan without `block`; nil when it is no longer there.
    func removing(_ block: PlanBlock) -> [PlanBlock]? {
        guard let at = place(of: block) else { return nil }
        var result = self
        result.remove(at: at)
        return result
    }
}

public enum PlanBlockWords {
    public static let changedMeanwhile = "This block was changed or removed in the meantime, so nothing was written. Look at the plan and try again."
}
