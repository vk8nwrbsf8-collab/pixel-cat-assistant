import XCTest
@testable import PixelCatAssistantCore

final class ReminderScheduleTests: XCTestCase {
    func testDailyReminderTriggersOncePerDayAtMatchingMinute() {
        let reminder = Reminder(
            id: UUID(),
            time: "09:30",
            date: nil,
            text: "Drink water",
            recurrence: .daily,
            lastTriggeredDate: nil,
            enabled: true
        )
        let firstDate = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 15,
            hour: 9,
            minute: 30
        ).date!

        XCTAssertTrue(reminder.shouldTrigger(at: firstDate, calendar: firstDate.calendarUTC))
        XCTAssertFalse(reminder.markedTriggered(on: firstDate, calendar: firstDate.calendarUTC).shouldTrigger(at: firstDate, calendar: firstDate.calendarUTC))
    }

    func testSpecificDateReminderOnlyTriggersOnMatchingDate() {
        let reminder = Reminder(
            id: UUID(),
            time: "18:05",
            date: "2026-05-20",
            text: "Pay rent",
            recurrence: .specificDate,
            lastTriggeredDate: nil,
            enabled: true
        )
        let matchingDate = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 20,
            hour: 18,
            minute: 5
        ).date!
        let wrongDate = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 21,
            hour: 18,
            minute: 5
        ).date!

        XCTAssertTrue(reminder.shouldTrigger(at: matchingDate, calendar: matchingDate.calendarUTC))
        XCTAssertFalse(reminder.shouldTrigger(at: wrongDate, calendar: wrongDate.calendarUTC))
    }

    func testWeekdayReminderDoesNotTriggerOnWeekend() {
        let reminder = Reminder(
            id: UUID(),
            time: "09:00",
            date: nil,
            text: "Work standup",
            recurrence: .weekday,
            lastTriggeredDate: nil,
            enabled: true
        )
        let saturday = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 16,
            hour: 9,
            minute: 0
        ).date!

        XCTAssertFalse(reminder.shouldTrigger(at: saturday, calendar: saturday.calendarUTC))
    }

    func testMonthlyReminderTriggersOnMatchingDayOfMonth() {
        let reminder = Reminder(
            id: UUID(),
            time: "08:15",
            date: "2026-01-20",
            text: "Pay bill",
            recurrence: .monthly,
            lastTriggeredDate: nil,
            enabled: true
        )
        let mayTwentieth = DateComponents(
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(secondsFromGMT: 0),
            year: 2026,
            month: 5,
            day: 20,
            hour: 8,
            minute: 15
        ).date!

        XCTAssertTrue(reminder.shouldTrigger(at: mayTwentieth, calendar: mayTwentieth.calendarUTC))
    }
}

private extension Date {
    var calendarUTC: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }
}
