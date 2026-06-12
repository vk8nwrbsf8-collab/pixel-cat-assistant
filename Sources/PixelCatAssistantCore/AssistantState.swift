import Combine
import Foundation

@MainActor
public final class AssistantState: ObservableObject {
    @Published public var catName: String { didSet { saveSettings() } }
    @Published public var catSkin: CatSkin { didSet { saveSettings() } }
    @Published public var reminders: [Reminder] { didSet { saveSettings() } }
    @Published public var sedentarySettings: SedentarySettings { didSet { saveSettings() } }
    @Published public var catScale: Double { didSet { saveSettings() } }
    @Published public var windowOpacity: Double { didSet { saveSettings() } }
    @Published public var alwaysOnTop: Bool { didSet { saveSettings() } }
    @Published public var savedWindowX: Double { didSet { saveSettings() } }
    @Published public var savedWindowY: Double { didSet { saveSettings() } }

    @Published public var mode: CatMode = .patrol
    @Published public var facing: Facing = .right
    @Published public var patrolOffsetX: Double = 0
    @Published public var catFrame: CatFrame = .idle
    @Published public var speech: SpeechBubble?
    @Published public var activeReminder: Reminder?
    @Published public var isSettingsVisible = false
    @Published public var isHovered = false
    @Published public var showZzz = false
    @Published public var shouldExit = false

    private var timer: Timer?
    private var tickCount = 0
    private var stateStartedAt = Date()
    private var continuousUseStartedAt = Date()
    private var lastCatInteractionAt = Date()
    private var lastHoverMeowAt: Date?
    /// hover 离开的防抖任务：延迟 150ms 再真正清除 isHovered，
    /// 避免点击时 onHover false/true 瞬切导致猫图像闪烁
    private var hoverLeaveTask: Task<Void, Never>?

    private let defaults: UserDefaults
    private let settingsKey = "pixel-cat-assistant.settings.v1"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        let stored = Self.loadSettings(from: defaults, key: settingsKey)

        catName = stored.catName
        catSkin = stored.catSkin
        reminders = stored.reminders
        sedentarySettings = stored.sedentarySettings
        catScale = stored.catScale
        windowOpacity = stored.windowOpacity
        alwaysOnTop = stored.alwaysOnTop
        savedWindowX = stored.savedWindowX
        savedWindowY = stored.savedWindowY
    }

    public func start() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.tick(now: Date())
            }
        }
    }

    public func stop() {
        timer?.invalidate()
        timer = nil
    }

    public func recordActivity() {
        let now = Date()
        if now.timeIntervalSince(continuousUseStartedAt) > 5 * 60 {
            continuousUseStartedAt = now
        }
    }

    public func interactWithCat() {
        let now = Date()
        lastCatInteractionAt = now
        continuousUseStartedAt = now
    }

    public func openSettings() {
        isSettingsVisible = true
        interactWithCat()
        showSpeech("Meow!", duration: 1.5, top: false)
    }

    public func handleCatTap() {
        interactWithCat()

        switch mode {
        case .goodbye, .exiting, .acknowledgeExit:
            return
        case .sleeping:
            setMode(.wakingUp)
            showSpeech("Wuwa!", duration: 2, top: false)
        case .sedentaryWarn, .sedentaryMelt:
            setMode(.acknowledge)
            showSpeech("^ ^", duration: 1, top: false)
        case .reminding:
            acknowledgeActiveReminder()
        case .patrol, .wakingUp, .acknowledge:
            openSettings()
        }
    }

    public func handleCatDoubleTap() {
        interactWithCat()
        if mode == .sleeping {
            openSettings()
        } else {
            handleCatTap()
        }
    }

    public func handleHoverEnter(now: Date = Date()) {
        // 取消正在倒计时的离开防抖任务（鼠标重新进入）
        hoverLeaveTask?.cancel()
        hoverLeaveTask = nil
        isHovered = true
        lastHoverMeowAt = now
        interactWithCat()
        if mode == .patrol, !isSettingsVisible {
            showSpeech("Meow!", duration: 1.5, top: false)
        }
    }

    public func handleHoverLeave() {
        // 防抖：延迟 150ms 再真正离开，避免点击瞬间 hover 抖动导致猫闪烁
        hoverLeaveTask?.cancel()
        hoverLeaveTask = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 150_000_000)
            guard !Task.isCancelled else { return }
            self.isHovered = false
            self.lastHoverMeowAt = nil
            self.interactWithCat()
            if self.mode == .patrol, self.speech?.text == "Meow!" {
                self.speech = nil
            }
            self.hoverLeaveTask = nil
        }
    }

    public func requestGoodbye() {
        guard mode != .exiting else { return }
        setMode(.goodbye)
        speech = nil
        isSettingsVisible = false
    }

    public func confirmExit() {
        setMode(.exiting)
        showSpeech("咪..", duration: 2, top: false)
    }

    public func cancelExit() {
        setMode(.acknowledgeExit)
        showSpeech("^ ^", duration: 2, top: false)
    }

    public func closeSettings() {
        isSettingsVisible = false
    }

    public func acknowledgeActiveReminder() {
        activeReminder = nil
        speech = nil
        setMode(.patrol)
    }

    public func addReminder(time: String, date: String?, text: String, recurrence: RecurrenceType) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        reminders.append(Reminder(
            id: UUID(),
            time: time,
            date: (recurrence == .specificDate || recurrence == .monthly) ? date : nil,
            text: trimmed,
            recurrence: recurrence,
            lastTriggeredDate: nil,
            enabled: true
        ))
    }

    public func updateReminder(_ reminder: Reminder) {
        reminders = reminders.map { existing in
            if existing.id == reminder.id {
                var updated = reminder
                updated.lastTriggeredDate = nil
                return updated
            }
            return existing
        }
    }

    public func toggleReminder(id: UUID) {
        reminders = reminders.map { reminder in
            guard reminder.id == id else { return reminder }
            var copy = reminder
            copy.enabled.toggle()
            return copy
        }
    }

    public func clearAllReminders() {
        reminders.removeAll()
    }

    public func removeReminder(id: UUID) {
        reminders.removeAll { $0.id == id }
    }

    public func saveWindowOrigin(x: Double, y: Double) {
        savedWindowX = x
        savedWindowY = y
    }

    public func tick(now: Date, calendar: Calendar = .current) {
        tickCount += 1

        if let expiresAt = speech?.expiresAt, now >= expiresAt {
            speech = nil
        }

        updateHoverSpeech(now: now)
        updateTimedModes(now: now)
        checkReminders(now: now, calendar: calendar)
        checkSedentary(now: now)
        updateCatFrame(now: now)
    }

    private func checkReminders(now: Date, calendar: Calendar) {
        guard mode != .reminding else { return }
        let matchingIndexes = reminders.indices.filter { reminders[$0].shouldTrigger(at: now, calendar: calendar) }
        guard let index = matchingIndexes.last else { return }

        let reminder = reminders[index]
        for matchingIndex in matchingIndexes {
            reminders[matchingIndex] = reminders[matchingIndex].markedTriggered(on: now, calendar: calendar)
        }
        activeReminder = reminder
        setMode(.reminding)
        showSpeech("「\(reminder.text)」!", duration: 5 * 60, top: true)
    }

    private func checkSedentary(now: Date) {
        guard !isSettingsVisible else { return }
        guard mode == .patrol || mode == .sleeping else { return }

        if sedentarySettings.stretchEnabled,
           now.timeIntervalSince(continuousUseStartedAt) >= Double(sedentarySettings.stretchMinutes * 60) {
            setMode(.sedentaryWarn)
            showSpeech("起来玩!", duration: 60, top: true)
            return
        }

        if sedentarySettings.sleepEnabled,
           mode == .patrol,
           now.timeIntervalSince(lastCatInteractionAt) >= Double(sedentarySettings.sleepMinutes * 60) {
            setMode(.sleeping)
            speech = nil
        }
    }

    private func updateTimedModes(now: Date) {
        let elapsed = now.timeIntervalSince(stateStartedAt)
        switch mode {
        case .acknowledge where elapsed >= 1:
            setMode(.patrol)
        case .acknowledgeExit where elapsed >= 2:
            setMode(.patrol)
        case .wakingUp where elapsed >= 2:
            setMode(.patrol)
        case .sedentaryWarn where elapsed >= 60:
            setMode(.sedentaryMelt)
            showSpeech("哼哼!", duration: 5, top: false)
        case .sedentaryMelt where elapsed >= 5 * 60:
            setMode(.sleeping)
            speech = nil
        case .reminding where elapsed >= 5 * 60:
            acknowledgeActiveReminder()
        case .sleeping where elapsed >= 10 * 60:
            setMode(.wakingUp)
            showSpeech("Wuwa!", duration: 1, top: false)
        case .exiting where elapsed >= 2:
            shouldExit = true
        default:
            break
        }
    }

    private func updateCatFrame(now: Date) {
        switch mode {
        case .patrol:
            if isHovered || isSettingsVisible {
                catFrame = tickCount.isMultiple(of: 30) ? .idleBlink : .idle
                return
            }
            catFrame = tickCount.isMultiple(of: 4) ? .walk1 : .walk2
            var motion = PatrolMotion(offsetX: patrolOffsetX, facing: facing)
            motion.advance(maxOffset: patrolMaxOffset, step: patrolStep)
            patrolOffsetX = motion.offsetX
            facing = motion.facing
        case .sleeping:
            showZzz = (tickCount / 30).isMultiple(of: 2)
            if isHovered {
                catFrame = tickCount.isMultiple(of: 50) ? .meltSleepTail : .meltSleep
            } else {
                catFrame = .meltSleep
            }
        case .sedentaryWarn, .reminding, .acknowledge, .wakingUp, .acknowledgeExit, .goodbye, .exiting:
            catFrame = .idle
        case .sedentaryMelt:
            showZzz = false
            catFrame = .meltEyes
        }
        if mode != .sleeping {
            showZzz = false
        }
    }

    private func setMode(_ newMode: CatMode) {
        mode = newMode
        stateStartedAt = Date()
    }

    private func showSpeech(_ text: String, duration: TimeInterval, top: Bool) {
        speech = SpeechBubble(text: text, expiresAt: Date().addingTimeInterval(duration), top: top)
    }

    private func updateHoverSpeech(now: Date) {
        guard isHovered, mode == .patrol, !isSettingsVisible else { return }
        guard let lastHoverMeowAt else { return }
        if now.timeIntervalSince(lastHoverMeowAt) >= 10 {
            self.lastHoverMeowAt = now
            showSpeech("Meow!", duration: 1.5, top: false)
        }
    }

    public func forceModeForTesting(_ mode: CatMode) {
        setMode(mode)
    }

    private var patrolMaxOffset: Double {
        210
    }

    private var patrolStep: Double {
        4
    }

    private func saveSettings() {
        let settings = PersistedSettings(
            catName: catName,
            catSkin: catSkin,
            reminders: reminders,
            sedentarySettings: sedentarySettings,
            catScale: catScale,
            windowOpacity: windowOpacity,
            alwaysOnTop: alwaysOnTop,
            savedWindowX: savedWindowX,
            savedWindowY: savedWindowY
        )
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: settingsKey)
    }

    private static func loadSettings(from defaults: UserDefaults, key: String) -> PersistedSettings {
        guard
            let data = defaults.data(forKey: key),
            let settings = try? JSONDecoder().decode(PersistedSettings.self, from: data)
        else {
            return .defaults
        }
        return settings
    }
}

private struct PersistedSettings: Codable {
    var catName: String
    var catSkin: CatSkin
    var reminders: [Reminder]
    var sedentarySettings: SedentarySettings
    var catScale: Double
    var windowOpacity: Double
    var alwaysOnTop: Bool
    var savedWindowX: Double
    var savedWindowY: Double

    static let defaults = PersistedSettings(
        catName: "咪咪",
        catSkin: .black,
        reminders: [],
        sedentarySettings: .defaults,
        catScale: 5,
        windowOpacity: 1,
        alwaysOnTop: true,
        savedWindowX: 0,
        savedWindowY: 0
    )
}
