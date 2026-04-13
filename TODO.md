# TODO

## Open

- [ ] **Zoom the ruler slider around the selected minute** — visually emphasise the center of the ruler: scale ticks (and maybe labels) near the center caret so the picked value "pops" out. Smooth falloff toward the edges.
- [ ] **Stats view** — new screen showing total practice time, number of sessions, active days, and longest streak. Persist completed sessions (UserDefaults or SwiftData, each record = start date + duration). Add an entry point from `SetupView`.

## Done

- [x] Initial scaffold: SwiftUI app, XcodeGen project, singing-bell audio, background-audio capability.
- [x] Ruler-style minute picker (1–90 min, haptic ticks, slide to pick).
