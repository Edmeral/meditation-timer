# TODO

## Open

- [ ] **Stats view** — new screen showing total practice time, number of sessions, active days, and longest streak. Persist completed sessions (UserDefaults or SwiftData, each record = start date + duration). Add an entry point from `SetupView`.
- [ ] **Setup tests and CI on GitHub Actions** — add unit/UI test targets, write initial tests (TimerEngine logic, IntervalBell offsets, etc.), and configure a GitHub Actions workflow to build and run tests on push/PR.

## Small UI enhancements
- [ ] **Make the Pause resume button next to the bottom edge**.
- [ ] **Remove the X button (top left)**


## Non Claude tasks
- [ ] **Add Screenshots to the README**
- [ ] **Provide a downloadable file to sideload in Github** (it needs to be checked to verify if that works)'
- [ ] **Launcher icon** — source or design a 1024×1024 app icon and drop it into `MeditationTimer/Assets.xcassets/AppIcon.appiconset/`.

## Done

- [x] Initial scaffold: SwiftUI app, XcodeGen project, singing-bell audio, background-audio capability.
- [x] Ruler-style minute picker (1–90 min, haptic ticks, slide to pick).
- [x] Lock-screen live timer — ActivityKit Live Activity (lock screen + Dynamic Island) via new `MeditationTimerWidgets` extension.
- [x] Bell rings when screen is locked — bells scheduled as local notifications with bundled `bell.caf` sound; foreground notifications play sound only (no banner).
- [x] Remember settings across app shutdowns — selected minutes and interval bell persisted via `@AppStorage`.
- [x] Zoom ruler around selected minute — gaussian scale falloff on tick/label size so the center tick pops and far ticks shrink to half-size.
