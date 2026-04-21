# Meditation Timer

A small SwiftUI meditation timer. Pick a duration, choose an interval bell, and the singing bowl rings at start, each interval, and at the end.

<img width="30%" alt="image" src="https://github.com/user-attachments/assets/aaad6ab9-fab0-4079-bc2e-201e98d80870" />


## What you need

- **macOS**
- **Xcode** (full app, not just Command Line Tools) — install from the Mac App Store (~15 GB). The simulator SDK ships with it.
- **An Apple ID** — the free personal team is enough to install on your own iPhone (7-day provisioning).

## Run on the iOS Simulator

After Xcode is installed:

```sh
cd /Users/aissam/dev/meditation_timer
# If you edit project.yml later, regenerate with:
xcodegen generate
open MeditationTimer.xcodeproj
```

In Xcode:

1. Pick a destination at the top — e.g. **iPhone 15** under iOS Simulator.
2. Press the **Run** button (⌘R).

## Run on your iPhone

1. Connect your iPhone via USB (the first time — after that it works wirelessly on the same Wi-Fi).
2. On the iPhone: **Settings → Privacy & Security → Developer Mode → On**, then restart the phone.
3. In Xcode: **Project → MeditationTimer target → Signing & Capabilities**.
   - **Team**: pick your personal Apple ID team (add one via Xcode → Settings → Accounts).
   - **Bundle Identifier**: must be unique — change `com.aissam.meditationtimer` to e.g. `com.yourname.meditationtimer`.
4. Select your iPhone as the destination at the top of Xcode.
5. Press **Run** (⌘R). First launch the iPhone will ask you to trust the developer: **Settings → General → VPN & Device Management → Trust**.

With a free Apple ID the signed build expires after 7 days; just re-run from Xcode to refresh it.

## Project layout

```
MeditationTimer/
├── MeditationTimerApp.swift      # app entry + audio session
├── Info.plist                    # UIBackgroundModes=audio so bells play with screen locked
├── Views/
│   ├── SetupView.swift           # duration picker + "Begin"
│   ├── RunningView.swift         # countdown screen
│   └── IntervalPickerView.swift  # "Every 5 Minutes" etc.
├── Models/
│   ├── TimerEngine.swift         # state, ticking, bell scheduling
│   └── IntervalBell.swift        # interval options
├── Audio/
│   └── BellPlayer.swift          # AVAudioPlayer wrapper
├── Assets.xcassets/              # accent color + empty AppIcon slot
└── Resources/
    └── bell.mp3                  # the singing bowl sound
```

Durations available (minutes): 1, 2, 3, 4, 5, 10, 15, 20, 25, 30, 45, 60, 90.
Interval options: none, every 1/2/5/10/15 min, or halfway.
