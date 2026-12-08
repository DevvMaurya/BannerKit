import XCTest
@testable import BannerKit

final class BannerLayoutTests: XCTestCase {
    private let config = BannerConfiguration()   // margins 8/16, maxWidth 520, top, centered

    func testCompactPhoneUsesFullWidthInsideSafeArea() {
        let frame = BannerLayout.frame(
            in: CGRect(x: 0, y: 0, width: 390, height: 844),
            safeArea: UIEdgeInsets(top: 59, left: 0, bottom: 34, right: 0),
            configuration: config,
            height: { _ in 60 }
        )
        XCTAssertEqual(frame, CGRect(x: 16, y: 67, width: 358, height: 60))
    }

    func testWideScreenCapsWidthAndCenters() {
        let frame = BannerLayout.frame(
            in: CGRect(x: 0, y: 0, width: 1000, height: 700),
            safeArea: .zero,
            configuration: config,
            height: { _ in 60 }
        )
        XCTAssertEqual(frame.width, 520)
        XCTAssertEqual(frame.midX, 500, accuracy: 0.5)
    }

    func testBottomPositionSitsAboveBottomSafeArea() {
        var c = config
        c.position = .bottom
        let frame = BannerLayout.frame(
            in: CGRect(x: 0, y: 0, width: 390, height: 844),
            safeArea: UIEdgeInsets(top: 59, left: 0, bottom: 34, right: 0),
            configuration: c,
            height: { _ in 60 }
        )
        XCTAssertEqual(frame.maxY, 844 - 34 - 8)
    }

    func testExclusionRectMovesBannerToWidestFreeRegion() {
        let crease = CGRect(x: 400, y: 0, width: 20, height: 700)
        let frame = BannerLayout.frame(
            in: CGRect(x: 0, y: 0, width: 1000, height: 700),
            safeArea: .zero,
            configuration: config,
            exclusions: [crease],
            height: { _ in 60 }
        )
        XCTAssertFalse(frame.intersects(crease))
        XCTAssertGreaterThanOrEqual(frame.minX, crease.maxX)
    }

    func testRightToLeftSwapsLeadingAlignment() {
        var c = config
        c.alignment = .leading
        let frame = BannerLayout.frame(
            in: CGRect(x: 0, y: 0, width: 1000, height: 700),
            safeArea: .zero,
            configuration: c,
            isRTL: true,
            height: { _ in 60 }
        )
        XCTAssertEqual(frame.maxX, 984)
    }
}
