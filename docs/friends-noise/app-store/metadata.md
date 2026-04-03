# Friends Noise App Store Metadata

## Recommended Listing

- App Name: `Friends Noise`
- Subtitle: `Instant Soundboard for Friends`
- Primary Category: `Entertainment`
- Secondary Category: `Utilities` (optional)
- Age Rating: `9+` recommended

Age rating rationale:
This is an inference from the current product concept. The app centers on jokes, prank sounds, and crude-humor-adjacent reactions such as fart and fail buzzer sounds, which is safer to position as mild crude humor than `4+`.

## App Name Options

### Recommended
`Friends Noise`

Why:
- Clean, short, memorable.
- Matches the repository and in-app title.
- Leaves room for a strong subtitle.

### Backup Options
`Noise Button`

`Reaction Board`

`Meme Soundboard`

## Subtitle Options

### Recommended
`Instant Soundboard for Friends`

### Alternatives
`Record, Play, Share Reactions`

`Funny Buttons in Seconds`

`Built-In and Custom Sounds`

## Promotional Text

Recommended:

`Record a moment, turn it into a playable button, and fire it back in seconds with built-in reactions, favorites, recents, and easy sharing.`

Why this version:
- Speaks to the core loop first.
- Mentions the built-in library and retention hooks.
- Stays safely under Apple's 170-character limit.

## Description

Recommended long description:

`Friends Noise is a fast, playful soundboard built for inside jokes, group chats, and perfect reaction timing.

Start with a built-in library of crowd-pleasers like air horn, laugh, applause, rimshot, fail buzzer, and more. Want something personal? Record your own clip and turn it into a playable button in seconds.

Use Friends Noise to:

- Build a pocket reaction board for parties, game nights, office jokes, and friend groups
- Record custom sounds and replay them instantly
- Keep your best clips close with Favorites
- Reopen recently used sounds from Recents
- Share audio through the iOS share sheet

Why people will love it:

- Fast tap-to-play reactions
- Simple local recording flow
- Built-in funny sound effects from the first launch
- Lightweight interface with no account setup
- Easy sound management for your own recordings

Whether you need a rimshot, a fake fail buzzer, an applause break, or your own custom voice clip, Friends Noise keeps the joke one tap away.`

Simulator-verification note:
The current live UI supports the positioning above, but avoid claiming always-visible share/favorite buttons on each card unless you ship that UI. The simulator build I inspected shows clean sound cards with actions surfaced more minimally.

## Keywords

Recommended keyword field:

`soundboard,pranks,funny sounds,meme,audio recorder,reactions,air horn,laugh,party,jokes`

Notes:
- This stays within Apple's 100-byte keyword limit.
- It avoids repeating the app name.
- It avoids third-party brand names such as WhatsApp, which Apple disallows in keywords.

## App Review Notes

Recommended review notes:

`Friends Noise is a local-first reaction soundboard for iPhone. The app opens directly to a grid of built-in sounds and does not require account creation or sign-in.

Microphone access is requested only when the user starts recording a custom sound. Recordings are stored locally on-device. Built-in sounds are bundled with the app. Shared audio is initiated only by the user through the standard iOS share sheet.

There are no paid features, no hidden onboarding steps, and no remote content required to test the main flows.

Known issue in the current wrapper project: the widget extension metadata needs correction for normal simulator install/archive flow. The main app itself builds and runs.`

## Support URL

You need a real support URL before submission. Recommended structure:

- Support URL: `https://yourdomain.com/friends-noise/support`
- Marketing URL: `https://yourdomain.com/friends-noise`
- Privacy Policy URL: `https://yourdomain.com/friends-noise/privacy`

The support page should include:
- support email
- legal/business name
- reply SLA or support hours
- short FAQ

## Copyright

Recommended format:

`2026 Your Name or Studio Name`

Example:

`2026 Can Kocakulak`

## Export Compliance

Likely position:

`Probably exempt / standard Apple platform encryption only`

Important:
This is an inference, not a final legal determination. The repository currently shows audio, SwiftUI, AVFoundation, and share-sheet usage, but no obvious custom cryptography. Confirm this in App Store Connect when you answer export compliance questions.

## Privacy Nutrition Label

Likely position based on the repository:

`Data Not Collected`

Why:
- No analytics SDKs are visible.
- No auth flow is visible.
- No backend calls are visible.
- Audio recording appears to stay on-device unless the user explicitly shares a file.

Important:
This is an inference from source inspection. Re-verify after checking the final build, third-party SDKs, and any hidden telemetry or crash-reporting integrations.

## App Tags

App tags in App Store Connect are not free-form SEO keywords. If tag selection is offered for your app, these are the product concepts most aligned with the current experience:

- Funny Sounds
- Soundboard
- Pranks
- Reaction Audio
- Party Fun

Use them only if App Store Connect surfaces matching approved tags for your category and storefront.
