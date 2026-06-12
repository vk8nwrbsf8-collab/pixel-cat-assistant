import XCTest
@testable import PixelCatAssistantCore

@MainActor
final class AssistantStateInteractionTests: XCTestCase {
    func testReminderAtCurrentMinuteSwitchesToRemindingMode() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.reminder")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.reminder")
        let state = AssistantState(defaults: defaults)
        let now = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 15,
            hour: 10,
            minute: 45
        ).date!
        state.reminders = [
            Reminder(
                id: UUID(),
                time: "10:45",
                date: nil,
                text: "Stand up",
                recurrence: .daily,
                lastTriggeredDate: nil,
                enabled: true
            )
        ]

        state.tick(now: now, calendar: now.calendarUTC)

        XCTAssertEqual(state.mode, .reminding)
        XCTAssertEqual(state.activeReminder?.text, "Stand up")
        XCTAssertEqual(state.speech?.text, "「Stand up」!")
    }

    func testSleepingCatTapWakesInsteadOfOpeningSettings() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.sleepingTap")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.sleepingTap")
        let state = AssistantState(defaults: defaults)
        state.forceModeForTesting(.sleeping)

        state.handleCatTap()

        XCTAssertEqual(state.mode, .wakingUp)
        XCTAssertFalse(state.isSettingsVisible)
        XCTAssertEqual(state.speech?.text, "Wuwa!")
    }

    func testSedentaryCatTapAcknowledgesInsteadOfOpeningSettings() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.sedentaryTap")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.sedentaryTap")
        let state = AssistantState(defaults: defaults)
        state.forceModeForTesting(.sedentaryWarn)

        state.handleCatTap()

        XCTAssertEqual(state.mode, .acknowledge)
        XCTAssertFalse(state.isSettingsVisible)
        XCTAssertEqual(state.speech?.text, "^ ^")
    }

    func testSameMinuteRemindersShowLastInsertedAndMarkAllTriggered() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.sameMinute")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.sameMinute")
        let state = AssistantState(defaults: defaults)
        let now = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 15,
            hour: 12,
            minute: 0
        ).date!
        state.reminders = [
            Reminder(id: UUID(), time: "12:00", date: nil, text: "First", recurrence: .daily, lastTriggeredDate: nil, enabled: true),
            Reminder(id: UUID(), time: "12:00", date: nil, text: "Last", recurrence: .daily, lastTriggeredDate: nil, enabled: true)
        ]

        state.tick(now: now, calendar: now.calendarUTC)

        XCTAssertEqual(state.activeReminder?.text, "Last")
        XCTAssertEqual(state.reminders.map(\.lastTriggeredDate), ["2026-05-15", "2026-05-15"])
    }

    func testHoverInPatrolStopsWalkingAndShowsMeow() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.hover")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.hover")
        let state = AssistantState(defaults: defaults)
        let before = state.patrolOffsetX

        state.handleHoverEnter(now: Date(timeIntervalSince1970: 0))
        state.tick(now: Date(timeIntervalSince1970: 1))

        XCTAssertTrue(state.isHovered)
        XCTAssertEqual(state.speech?.text, "Meow!")
        XCTAssertEqual(state.catFrame, .idle)
        XCTAssertEqual(state.patrolOffsetX, before)
    }

    func testExitFlowCanBeConfirmedOrCancelled() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.exit")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.exit")
        let state = AssistantState(defaults: defaults)

        state.requestGoodbye()
        XCTAssertEqual(state.mode, .goodbye)
        XCTAssertNil(state.speech)

        state.cancelExit()
        XCTAssertEqual(state.mode, .acknowledgeExit)
        XCTAssertEqual(state.speech?.text, "^ ^")

        state.requestGoodbye()
        state.confirmExit()
        XCTAssertEqual(state.mode, .exiting)
        XCTAssertEqual(state.speech?.text, "咪..")
    }

    func testOpeningSettingsKeepsCurrentPatrolOffsetAndShowsIdleFrame() {
        let defaults = UserDefaults(suiteName: "AssistantStateInteractionTests.settingsPosition")!
        defaults.removePersistentDomain(forName: "AssistantStateInteractionTests.settingsPosition")
        let state = AssistantState(defaults: defaults)
        let now = Date(timeIntervalSince1970: 0)
        state.tick(now: now)
        state.tick(now: now.addingTimeInterval(0.1))
        let offsetBeforeSettings = state.patrolOffsetX

        state.openSettings()
        state.tick(now: now.addingTimeInterval(0.2))

        XCTAssertEqual(state.patrolOffsetX, offsetBeforeSettings)
        XCTAssertEqual(state.catFrame, .idle)
    }
}

private extension Date {
    var calendarUTC: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }
}
