import UIKit

/// Pure geometry. No UIKit views involved, so it is easy to unit test and has no
/// knowledge of specific devices: it only reacts to the container size, safe area
/// and (optionally) exclusion rects. That is what lets one layout serve iPhone,
/// iPad and a foldable such as iPhone Duo in either posture.
enum BannerLayout {
    static func frame(
        in container: CGRect,
        safeArea: UIEdgeInsets,
        configuration c: BannerConfiguration,
        exclusions: [CGRect] = [],
        isRTL: Bool = false,
        height: (CGFloat) -> CGFloat
    ) -> CGRect {
        let minX = container.minX + safeArea.left + c.margins.left
        let maxX = max(minX, container.maxX - safeArea.right - c.margins.right)
        let full = minX...maxX

        func place(in range: ClosedRange<CGFloat>) -> CGRect {
            let available = range.upperBound - range.lowerBound
            let width = min(c.maxWidth, available)
            let h = height(width)

            let x: CGFloat
            switch (c.alignment, isRTL) {
            case (.center, _):
                x = range.lowerBound + (available - width) / 2
            case (.leading, false), (.trailing, true):
                x = range.lowerBound
            case (.trailing, false), (.leading, true):
                x = range.upperBound - width
            }

            let y: CGFloat
            switch c.position {
            case .top:
                y = container.minY + safeArea.top + c.margins.top
            case .bottom:
                y = container.maxY - safeArea.bottom - c.margins.bottom - h
            }
            return CGRect(x: x, y: y, width: width, height: h)
        }

        let preferred = place(in: full)
        let blockers = exclusions.filter { $0.intersects(preferred) }
        guard !blockers.isEmpty else { return preferred }

        // Cut the blocked x-ranges out of the usable range, then use the widest piece left.
        let gap = c.margins.left
        var ranges = [full]
        for blocker in blockers {
            let lo = blocker.minX - gap
            let hi = blocker.maxX + gap
            ranges = ranges.flatMap { seg -> [ClosedRange<CGFloat>] in
                if hi <= seg.lowerBound || lo >= seg.upperBound { return [seg] }
                var out: [ClosedRange<CGFloat>] = []
                if lo > seg.lowerBound { out.append(seg.lowerBound...lo) }
                if hi < seg.upperBound { out.append(hi...seg.upperBound) }
                return out
            }
        }
        guard let best = ranges.max(by: {
            ($0.upperBound - $0.lowerBound) < ($1.upperBound - $1.lowerBound)
        }) else { return preferred }
        return place(in: best)
    }
}
