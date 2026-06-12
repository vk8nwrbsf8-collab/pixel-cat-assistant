import Foundation
import SwiftUI

public enum RecurrenceType: String, Codable, CaseIterable, Identifiable {
    case once
    case daily
    case weekday
    case specificDate
    case monthly

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .once: return "Once"
        case .daily: return "Daily"
        case .weekday: return "Weekdays"
        case .specificDate: return "Specific Date"
        case .monthly: return "Monthly"
        }
    }
}

public enum CatSkin: String, Codable, CaseIterable, Identifiable {
    case black
    case white
    case orange
    case grey
    case cow

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .black: return "黑色 Black"
        case .white: return "白色 White"
        case .orange: return "橘色 Orange"
        case .grey: return "灰色 Grey"
        case .cow: return "奶牛色 Cow"
        }
    }
}

public enum CatMode: String, Codable {
    case patrol
    case sleeping
    case sedentaryWarn
    case sedentaryMelt
    case reminding
    case wakingUp
    case acknowledge
    case goodbye
    case exiting
    case acknowledgeExit
}

public enum CatFrame: String {
    case idle
    case idleBlink
    case walk1
    case walk2
    case meltSleep
    case meltSleepTail
    case meltEyes
}

public enum Facing: Equatable {
    case left
    case right
}

public struct PatrolMotion: Equatable {
    public var offsetX: Double
    public var facing: Facing

    public init(offsetX: Double = 0, facing: Facing = .right) {
        self.offsetX = offsetX
        self.facing = facing
    }

    public mutating func advance(maxOffset: Double, step: Double) {
        let signedStep = facing == .right ? step : -step
        offsetX += signedStep

        if offsetX >= maxOffset {
            offsetX = maxOffset
            facing = .left
        } else if offsetX <= -maxOffset {
            offsetX = -maxOffset
            facing = .right
        }
    }
}

public struct Reminder: Identifiable, Codable, Equatable {
    public var id: UUID
    public var time: String
    public var date: String?
    public var text: String
    public var recurrence: RecurrenceType
    public var lastTriggeredDate: String?
    public var enabled: Bool

    public init(id: UUID, time: String, date: String?, text: String, recurrence: RecurrenceType, lastTriggeredDate: String?, enabled: Bool) {
        self.id = id
        self.time = time
        self.date = date
        self.text = text
        self.recurrence = recurrence
        self.lastTriggeredDate = lastTriggeredDate
        self.enabled = enabled
    }

    public func shouldTrigger(at date: Date, calendar: Calendar = .current) -> Bool {
        guard enabled else { return false }
        let dateString = Self.dateString(from: date, calendar: calendar)
        guard lastTriggeredDate != dateString else { return false }
        guard time == Self.timeString(from: date, calendar: calendar) else { return false }

        switch recurrence {
        case .once, .daily:
            return true
        case .weekday:
            let weekday = calendar.component(.weekday, from: date)
            return weekday >= 2 && weekday <= 6
        case .specificDate:
            return self.date == dateString
        case .monthly:
            guard let reminderDay = self.date?.split(separator: "-").last.flatMap({ Int($0) }) else {
                return false
            }
            return reminderDay == calendar.component(.day, from: date)
        }
    }

    public func markedTriggered(on date: Date, calendar: Calendar = .current) -> Reminder {
        var copy = self
        copy.lastTriggeredDate = Self.dateString(from: date, calendar: calendar)
        return copy
    }

    public static func dateString(from date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }

    public static func timeString(from date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return String(format: "%02d:%02d", components.hour ?? 0, components.minute ?? 0)
    }
}

public struct SedentarySettings: Codable, Equatable {
    public var sleepEnabled: Bool
    public var sleepMinutes: Int
    public var stretchEnabled: Bool
    public var stretchMinutes: Int

    public init(sleepEnabled: Bool, sleepMinutes: Int, stretchEnabled: Bool, stretchMinutes: Int) {
        self.sleepEnabled = sleepEnabled
        self.sleepMinutes = sleepMinutes
        self.stretchEnabled = stretchEnabled
        self.stretchMinutes = stretchMinutes
    }

    public static let defaults = SedentarySettings(
        sleepEnabled: true,
        sleepMinutes: 5,
        stretchEnabled: true,
        stretchMinutes: 10
    )
}

public struct SpeechBubble: Equatable {
    public var text: String
    public var expiresAt: Date?
    public var top: Bool

    public init(text: String, expiresAt: Date?, top: Bool) {
        self.text = text
        self.expiresAt = expiresAt
        self.top = top
    }
}
