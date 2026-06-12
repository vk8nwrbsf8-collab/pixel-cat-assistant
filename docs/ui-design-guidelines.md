# Pixel Cat Assistant UI Design Guidelines

## Source Prototype

Use `pixel-cat-assistant/` as the visual and interaction reference.

Important prototype elements to preserve:

- Pixel cat sprite style.
- White speech bubble with black thick border.
- Chunky pixel shadow.
- Small playful messages like `Meow!`, `Wuwa!`, `起来玩!`.
- Settings grouped into cat profile, desktop behavior, sedentary tracker, reminders, and add reminder form.

## macOS Adaptation

The native app should not simulate a desktop background or Dock. The real macOS desktop is the environment.

The floating cat window should feel like a desktop pet:

- Transparent background.
- No normal window chrome.
- Clickable cat.
- Optional always-on-top behavior.
- Saved position.

## Visual Rules

- Use crisp pixel blocks for the cat.
- Use white panels with black outlines for pixel UI.
- Keep controls compact and readable.
- Avoid decorative gradients or unrelated visual effects.
- Keep settings practical and easy to scan.

## First-Version Design Tradeoff

The first SwiftUI version prioritizes stable native behavior over exact one-to-one visual parity. Future iterations can add richer patrol movement, more animation frames, and more polished settings controls.
