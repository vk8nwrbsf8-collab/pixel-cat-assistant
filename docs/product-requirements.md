# Pixel Cat Assistant Product Requirements

## Product Goal

Build a native macOS desktop pet assistant based on the `pixel-cat-assistant` prototype. The first usable milestone is an Xcode-runnable app that shows a floating pixel cat on the desktop.

## Target User

The first user is a beginner-friendly solo developer who wants a cute, lightweight desktop companion for reminders and healthy work rhythm nudges.

## First-Version Scope

- Show a transparent desktop floating pixel cat.
- Let the user click the cat to open settings.
- Let the user right-click the cat to open settings or quit.
- Render pixel-style speech bubbles inside the app, without macOS system notifications.
- Support reminder recurrence types from the prototype: once, daily, weekdays, specific date, monthly.
- Support cat name, cat skin, cat size, opacity, always-on-top, sedentary alert, sleep timing, and window position persistence.
- Store data locally with `UserDefaults`.

## Non-Goals For First Version

- No cloud sync.
- No login.
- No system notification permission.
- No App Store packaging.
- No auto-start installer.
- No React/WebView runtime.

## Acceptance Criteria

- The project opens in Xcode from `Package.swift`.
- The `PixelCatAssistantMac` scheme builds and runs.
- Running the app shows a floating transparent pixel cat window.
- Clicking the cat opens a pixel-style settings panel.
- Reminder schedule rules are covered by automated tests.
