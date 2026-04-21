# TODO

## Open

- [ ] **Zoom the ruler slider around the selected minute** — visually emphasise the center of the ruler: scale ticks (and maybe labels) near the center caret so the picked value "pops" out. Smooth falloff toward the edges.
- [ ] **Stats view** — new screen showing total practice time, number of sessions, active days, and longest streak. Persist completed sessions (UserDefaults or SwiftData, each record = start date + duration). Add an entry point from `SetupView`.
- [ ] **Launcher icon** — source or design a 1024×1024 app icon and drop it into `MeditationTimer/Assets.xcassets/AppIcon.appiconset/`.
- [ ] **Lock-screen live timer** — show the running session on the lock screen (and Dynamic Island) like the iOS Clock app's timer, using ActivityKit / Live Activities (requires a Widget Extension target + `NSSupportsLiveActivities`).
- [ ] **Setup tests and CI on GitHub Actions** — add unit/UI test targets, write initial tests (TimerEngine logic, IntervalBell offsets, etc.), and configure a GitHub Actions workflow to build and run tests on push/PR.
- [ ] **Remember the settings (interval frequency + last duration) across app shutdowns**
- [ ] **Make the bell ring when screen is locked**
- [ ] **Add Screenshots to the README**
- [ ] **Provide a downloadable file to sideload in Github** (it needs to be checked to verify if that works)'

## Done

- [x] Initial scaffold: SwiftUI app, XcodeGen project, singing-bell audio, background-audio capability.
- [x] Ruler-style minute picker (1–90 min, haptic ticks, slide to pick).
