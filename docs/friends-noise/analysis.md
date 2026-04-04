# Friends Noise Analysis

## Product Summary

Friends Noise is a SwiftUI iPhone-first soundboard app for quick group humor. The core loop is:

1. Tap the record button to capture audio.
2. Turn the recording into a playable sound tile.
3. Replay it instantly, favorite it, reopen it from recents, or share it through the iOS share sheet.

The app also ships with ten built-in reaction sounds such as air horn, laugh, applause, rimshot, and fail buzzer.

## Evidence From The Codebase

- `friends-noise/Sources/Views/ContentView.swift`: three-tab structure for All, Favorites, and Recents; primary red record CTA; processing overlay; toast feedback.
- `friends-noise/Sources/Views/SoundButtonView.swift`: playful sound cards, favorite/share context actions, destructive delete flow for user recordings.
- `friends-noise/Sources/Views/RecordingOverlayView.swift`: full-screen recording state with timer, pulse animation, and progress bar.
- `friends-noise/Sources/Services/AudioRecorder.swift`: microphone permission flow, 30-second maximum recording, minimum-duration rejection, local file writing.
- `friends-noise/Sources/Services/AudioPlayer.swift`: fast local playback, recent-sounds tracking, silent-mode playback intent.
- `friends-noise/Sources/Models/Sound.swift`: built-in sound catalog and lightweight metadata model.
- `HostApp-Info.plist`: microphone usage description exists, but only in Turkish today.

## Submission-Relevant Strengths

- Clear consumer value: instant reaction soundboard for friends.
- Fast, understandable feature set with low onboarding friction.
- No account required.
- Local-first behavior appears to dominate the current implementation.
- Accessibility work has started: VoiceOver labels/hints and Reduced Motion handling are visible in code.

## Simulator-Verified UI Notes

Verified from a real simulator launch through the wrapper app in `/Users/mcan/FriendsNoise`:

- The main screen is very simple and clean: title, sound count, centered red record button, 3-column grid, and bottom tabs.
- I captured deterministic English screenshot-mode states for `All`, `Recording`, `Playback`, `Favorites`, `Recent`, and `Share` to support App Store asset production.
- Sound tiles currently present emoji/label cards only. Visible share/favorite corner icons are not shown on the main cards in the live screen.
- Built-in sounds confirmed on the grid include `Victory`, `Sad Trombone`, `Rimshot`, `Crickets`, `Applause`, `Air Horn`, `Fail Buzzer`, `Drum`, `Laugh`, and `Fart`.
- The seeded marketing capture set currently renders 11 total sounds, 5 favorites, 4 recents, a recording overlay state, a highlighted playback state, and a real iOS share sheet state.

## Submission Gaps / Risks

1. There is no visible iOS app target or `@main` app entry point in the current workspace snapshot, so App Store archive/upload readiness is not proven from this repository state alone.
2. The current Swift Package build on macOS fails because `UIKit` is imported in `ShareSheet.swift`; that is expected for a package being compiled against macOS, but it means the local `swift build` result is not a submission signal.
3. Product-facing strings in the app are mostly Turkish, while the requested App Store package is English. English metadata with Turkish screenshots will feel inconsistent unless the app is localized or screenshots are produced for the Turkish storefront too.
4. The asset catalog contains only an App Icon placeholder manifest; there is no final 1024x1024 App Store icon file in the repository.
5. No support URL, marketing URL, or hosted privacy policy URL exists in the workspace.
6. Privacy Nutrition Labels cannot be finalized until you confirm there are no hidden SDKs or runtime data collection paths outside this repository.
7. The real screenshot set is now broad enough for a 6-image App Store page, but if you want even stronger merchandising later, the next meaningful additions would be a rename flow or a post-record-save confirmation state.

## Recommendation

Use this analysis as the basis for the App Store package in `docs/friends-noise/app-store/`. The package is ready for metadata, art direction, review notes, privacy copy, and screenshot planning, but the binary/archive side still needs final verification in Xcode.
