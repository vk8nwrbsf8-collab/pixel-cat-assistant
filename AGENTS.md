# Agent Working Instructions

## Required Reading Before Coding

Before changing code, read:

- `docs/product-requirements.md`
- `docs/technical-design.md`
- `docs/ui-design-guidelines.md`
- `docs/implementation-plan.md`
- latest file in `dev-logs/`

## Required Updates After Coding

After each development session:

- Update `docs/implementation-plan.md` if task status changes.
- Update `docs/technical-design.md` if architecture or important files change.
- Update today's `dev-logs/YYYY-MM-DD.md` with completed work and TODOs.
- Run `swift test` before claiming the project builds or tests pass.

## Project Paths

- Product requirements: `docs/product-requirements.md`
- Technical design: `docs/technical-design.md`
- UI design guidelines: `docs/ui-design-guidelines.md`
- Implementation plan: `docs/implementation-plan.md`
- Testing checklist: `docs/testing-checklist.md`
- Daily development logs: `dev-logs/`
- Core app logic: `Sources/PixelCatAssistantCore/`
- macOS app UI and windowing: `Sources/PixelCatAssistantMac/`
- Tests: `Tests/PixelCatAssistantMacTests/`

## Important Notes

- This project is a native macOS app, not a React/WebView wrapper.
- `pixel-cat-assistant/` is the design and behavior reference.
- First milestone is Xcode-runnable desktop floating cat.
- Keep first-version reminders inside the app only; do not add macOS system notifications yet.
- Prefer small, testable changes.

## 重要提示

- 写任何代码前必须完整阅读 `docs/technical-design.md`
- 写任何代码前必须完整阅读 `docs/product-requirements.md`
- 每完成一个重大功能或里程碑后，必须更新 `docs/technical-design.md`
