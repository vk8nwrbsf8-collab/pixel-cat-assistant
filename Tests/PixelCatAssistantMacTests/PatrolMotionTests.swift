import XCTest
@testable import PixelCatAssistantCore

final class PatrolMotionTests: XCTestCase {
    func testPatrolMovesRightUntilMaxThenTurnsLeft() {
        var motion = PatrolMotion(offsetX: 38, facing: .right)

        motion.advance(maxOffset: 40, step: 5)

        XCTAssertEqual(motion.offsetX, 40)
        XCTAssertEqual(motion.facing, .left)
    }

    func testPatrolMovesLeftUntilMinThenTurnsRight() {
        var motion = PatrolMotion(offsetX: -38, facing: .left)

        motion.advance(maxOffset: 40, step: 5)

        XCTAssertEqual(motion.offsetX, -40)
        XCTAssertEqual(motion.facing, .right)
    }
}
