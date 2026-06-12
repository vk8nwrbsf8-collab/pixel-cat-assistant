import XCTest
@testable import PixelCatAssistantCore

final class CatWindowLayoutTests: XCTestCase {
    func testSettingsLayoutIsTallEnoughForSettingsPanel() {
        XCTAssertGreaterThanOrEqual(AssistantWindowLayout.settings.height, 620)
        XCTAssertGreaterThanOrEqual(AssistantWindowLayout.settings.width, 420)
    }

    func testCatOnlyLayoutIsWideEnoughForVisiblePatrol() {
        XCTAssertGreaterThanOrEqual(AssistantWindowLayout.catOnly.width, 620)
    }
}
