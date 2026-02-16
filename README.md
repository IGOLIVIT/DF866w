# CalmPulse

**Breathing + Nervous System Reset Studio** — premium iOS app for ultra-short sessions (20 sec – 5 min). Switch your state: Calm, Focus, Sleep, Recharge.

## Requirements

- iOS 17+
- Xcode 15+ (Swift 5.9+)
- iPhone and iPad (adaptive layout)

## How to Run

1. Open `DF866w.xcodeproj` in Xcode.
2. Set the **DF866w** target’s minimum deployment to **iOS 17.0** (Project → DF866w → General → Minimum Deployments). The app uses SwiftData and requires iOS 17+.
3. Select the **DF866w** scheme and an iOS 17+ simulator or device.
4. Build and run (⌘R).
5. On first launch, complete the 4-screen onboarding (goal, intensity, optional reminders).

## Architecture

- **App/** – App entry (`DF866wApp`), root `ContentView`, `AppState` (onboarding vs main).
- **Core/** – `Theme` (spacing, colors, typography), `MoodTheme` (mood gradients and labels).
- **Components/** – Reusable UI: `PrimaryButton`, `CardSurface`.
- **Features/** – Onboarding, Home (state switch, quick reset, today plan, streak), Sessions (quick start + custom builder), Session Player (full-screen orb, phases, soundscapes, haptics), Library (by mood), Insights (local stats), Settings (theme, haptics, reminders, export/import, reset).
- **Models/** – SwiftData: `SessionTemplate`, `SessionLog`, `UserPreferences`.
- **Services/** – `PersistenceController` (SwiftData + seed), `SessionEngine` (timeline), `SessionRunner` (timer, pause/resume, backgrounding), `PreferencesService`, `StreakService`, `InsightsService`, `SoundscapeService`, `HapticsService`, `ReminderService`, `BuiltInSessions`.

## Permissions

- **Notifications** – Requested only if the user enables reminders in onboarding or Settings. Used for local reminders (morning reset, midday focus, evening wind-down).
- **HealthKit** – Not used in the current build. Can be added behind a feature flag for mindful minutes (with graceful permission denial).

## Tests

- **Unit tests** (Swift Testing): Session timeline correctness, phase boundaries, streak logic, custom builder duration. Run: **Product → Test** (⌘U).
- **UI tests** (XCTest): Launch, onboarding flow, tab navigation, mood switch. Run from Test navigator or `xcodebuild test`.

## Bundled Audio (Soundscapes)

The app expects four optional ambient loops in the app bundle. If missing, soundscape “None” is used and no error is shown.

To add soundscapes:

1. Add short loop files (e.g. 30–60 s, `.m4a` or `.mp3`) to the project:
   - `rain.m4a` – Rain
   - `ocean.m4a` – Ocean
   - `brownnoise.m4a` – Brown noise
   - `nightwind.m4a` – Night wind

2. Ensure they are included in the **DF866w** target (Copy Bundle Resources).

You can use royalty-free loops from your preferred source (e.g. Freesound, BBC Sound Effects) or generate simple tones for testing.

## QA Checklist

Before release, verify:

### Layout

- [ ] **iPhone SE (small)** – No clipped text; buttons and cards usable; scroll where needed.
- [ ] **iPhone 15 Pro Max (large)** – Spacing and hierarchy look correct.
- [ ] **iPad Air 11" (M3)** – Library split view (list | detail); no stretched/awkward gaps; touch targets ~44pt.

### Session & Backgrounding

- [ ] **Backgrounding mid-session** – Session pauses when app goes to background; resume on return; no time drift.
- [ ] **Audio interruptions** – Incoming call or other audio pauses soundscape; resume when appropriate (or leave off until user restarts).

### Notifications

- [ ] **Reminders permission** – Requested only when user turns on reminders (onboarding or Settings).
- [ ] **Reminder times** – Morning / Midday / Evening can be set and fire at the chosen time (test with short delay).

### Accessibility & Appearance

- [ ] **Reduce Motion** – Respected (e.g. orb animation simplified or static).
- [ ] **Dark mode** – All screens readable; gradients and cards look correct.
- [ ] **VoiceOver** – All main controls and labels announced; phase changes optional (session screen).
- [ ] **Dynamic Type** – Text scales; no clipping.

### Data & Settings

- [ ] **Export data** – Produces a JSON file (e.g. via Share sheet).
- [ ] **Reset progress** – Confirmation shown; only logs reset; library and preferences intact.
- [ ] **Theme** – System / Light / Dark applied across the app.

### Flows

- [ ] **Quick reset (20 s / 1 / 3 / 5 min)** – Starts correct session; can complete or end early; log created.
- [ ] **Emergency Calm** – Starts 20 s session from Home.
- [ ] **Custom session** – Build (inhale/hold/exhale/rest, duration), start, complete; appears in logs/insights.
- [ ] **Library** – Select mood; tap session; player opens; complete or end.

## License

Proprietary / as per project.
