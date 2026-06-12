# Pixel Cat Assistant Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a native macOS floating pixel cat assistant that can be opened and run from Xcode.

**Architecture:** AppKit owns the transparent floating window. SwiftUI owns the visible cat, speech bubble, and settings panel. Core behavior lives in a separate testable target.

**Tech Stack:** Swift 5.9, Swift Package Manager, AppKit, SwiftUI, Combine, XCTest.

---

## Task 1: Project Bootstrap

- [x] Create `Package.swift`.
- [x] Create `PixelCatAssistantCore` target.
- [x] Create `PixelCatAssistantMac` executable target.
- [x] Create `PixelCatAssistantMacTests` test target.
- [x] Verify with `swift test`.

## Task 2: Core Reminder Model

- [x] Add recurrence models.
- [x] Add reminder schedule matching.
- [x] Add tests for daily and specific-date reminders.
- [x] Verify with `swift test`.

## Task 3: Floating macOS App Shell

- [x] Add AppKit app entry point.
- [x] Add app delegate.
- [x] Add transparent floating `NSPanel`.
- [x] Save window position.
- [x] Verify with `swift test`.

## Task 4: First Native UI

- [x] Add pixel cat SwiftUI renderer.
- [x] Add speech bubble.
- [x] Add settings panel.
- [x] Add cat profile, desktop behavior, sedentary settings, reminders, and add reminder controls.
- [x] Verify with `swift test`.

## Task 5: Next Hardening Tasks

- [x] Add tested patrol movement inside the floating window.
- [x] Expand the floating window when settings opens so the settings panel is visible.
- [x] Move cat click state handling into `AssistantState`.
- [x] Add tests for weekday and monthly recurrence.
- [x] Add editing existing reminders.
- [x] Add hover pause, hover eye highlight, repeated Meow behavior, sleeping Zzz, and goodbye flow.
- [ ] Add a menu bar icon for reopening the cat after accidental close.
- [ ] Add a signed app packaging workflow after the Xcode experience is approved.
