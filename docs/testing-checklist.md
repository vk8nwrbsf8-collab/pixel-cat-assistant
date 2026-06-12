# Pixel Cat Assistant Testing Checklist

## Automated Checks

Run from the project root:

```bash
swift test
```

Expected result:

- Build completes.
- `ReminderScheduleTests` passes.
- No test failures.

## Xcode Run Check

1. Open Xcode.
2. Choose `File > Open`.
3. Select `/Users/shuyu/小猫助手！！/Package.swift`.
4. Select the `PixelCatAssistantMac` scheme.
5. Press Run.

Expected result:

- A small transparent floating window appears near the bottom of the screen.
- A pixel cat is visible.
- Clicking the cat opens the settings panel.
- Right-clicking the cat shows settings and quit actions.

## Manual Feature Checks

- Change cat name and close/reopen the app.
- Change cat skin.
- Change size and opacity.
- Toggle always-on-top.
- Add a reminder for the current minute and check that an app bubble appears.
- Move the floating window, quit, and reopen to confirm position persistence.
