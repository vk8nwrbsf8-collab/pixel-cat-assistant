# Pixel Cat Assistant Technical Design

## Technology Choice

The app uses a native macOS Swift Package:

- AppKit controls the transparent floating window.
- SwiftUI renders the cat, speech bubble, and settings panel.
- `UserDefaults` stores lightweight local settings and reminders.
- XCTest covers schedule rules and other testable app logic.

## Target Layout

- `Sources/PixelCatAssistantCore/`
  Shared models, schedule logic, app state, and persistence.
- `Sources/PixelCatAssistantMac/`
  macOS app entry point, AppKit window controller, and SwiftUI views.
- `Tests/PixelCatAssistantMacTests/`
  Automated behavior tests.

## Runtime Flow

1. `PixelCatAssistantMain` starts `NSApplication`.
2. `PixelCatAppDelegate` creates `AssistantState` and `FloatingCatWindowController`.
3. `FloatingCatWindowController` creates a borderless transparent `NSPanel`.
4. `CatSurfaceView` renders the visible UI.
5. `AssistantState` runs a timer to update cat animation, reminders, sedentary mode, and sleep mode.

## Patrol And Layout Behavior

- `PatrolMotion` owns the simple left-right patrol algorithm.
- `AssistantState.patrolOffsetX` stores the current horizontal cat offset.
- `CatSurfaceView` applies `patrolOffsetX` to the cat and speech bubble together, so reminders follow the cat.
- Opening settings no longer resets the displayed cat offset; the cat keeps its current desktop position and switches to idle while settings are open.
- `AssistantWindowLayout` stores tested window sizes for normal cat mode and settings mode.
- `FloatingCatWindowController` expands the transparent panel when settings open, then shrinks it when settings close.

## Dock-Edge Snapping And Multi-Monitor Policy

- The cat window always appears on the **primary display** (`NSScreen.main`) only. Secondary monitors are ignored.
- The window's Y origin is locked dynamically:
  - **Dock fixed / visible at bottom**: `NSScreen.main?.visibleFrame.minY` — the cat walks along the top edge of the Dock.
  - **Dock auto-hidden or on the side**: `NSScreen.main?.frame.minY` — the cat walks along the very bottom edge of the screen.
- `FloatingCatWindowController.catWindowBottomY(screen:)` encodes this rule: if `visibleFrame.minY > frame.minY` the Dock occupies the bottom, otherwise treat the screen bottom as the walking surface.
- `NSApplication.didChangeScreenParametersNotification` is observed so the window re-snaps immediately when Dock visibility or screen layout changes at runtime.
- `windowDidMove` re-locks the Y coordinate after any user drag, keeping the cat on the correct edge at all times.
- Only the X coordinate is persisted (`savedWindowX`); Y is always computed from the current screen layout on launch and after any screen change.

## Prototype Behavior Coverage

The native app mirrors the `pixel-cat-assistant` prototype state machine:

- Patrol, sleeping, sedentary warning, sedentary melt, reminding, waking up, acknowledge, goodbye, exiting, and acknowledge-exit modes.
- Hover pauses patrol, highlights eyes, and repeats `Meow!` while hovering.
- Sleeping mode shows `Zzz . . .` and changes tail animation while hovered.
- Reminder matching uses last-inserted visible reminder and marks all same-minute matches as triggered.
- Right-click opens the goodbye confirmation bubble instead of quitting immediately.
- Settings supports cat profile, skin, sedentary/sleep settings, reminder add/edit/delete/toggle, clear all, and date-based recurrence.

## Persistence

`AssistantState` stores settings as encoded JSON in `UserDefaults` under:

`pixel-cat-assistant.settings.v1`

This keeps the first version simple and local-only.

## Safety Principles

- Keep app logic in `PixelCatAssistantCore` so it can be tested.
- Keep AppKit code focused on window behavior only.
- Keep SwiftUI views focused on display and user input.
- Avoid network access and system permissions in the first version.
