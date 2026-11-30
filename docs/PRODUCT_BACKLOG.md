# PULSE Product & Engineering Backlog

> Living source of truth for product scope, engineering work, validation, and creator-content milestones.
> Keep this file updated as work is added, completed, descoped, or reordered. Do not mark code as Done until it has been built and verified in Xcode.

## Status legend

- `[ ]` Planned / not started
- `[~]` In progress or implemented but awaiting local validation
- `[x]` Completed and verified
- `[-]` Deferred / intentionally out of current scope

## Product direction

**PULSE — Beyond the code.**

A premium-feeling native iOS music experience where the audio visualization is the hero: frequency-aware, responsive to musical energy, and beautiful enough to become the signature of the app and its short-form demo videos.

### Product principles

1. The visualizer must respond to real audio data, not decorative random movement.
2. Playback, audio analysis, catalog providers, and rendering must have clear boundaries.
3. Build a reliable local-audio experience before adding streaming providers.
4. Keep the interface polished, accessible, and responsive.
5. Treat every major visual feature as a potential Reel/demo moment.

## Current snapshot

| Area | Status | Notes |
| --- | --- | --- |
| SwiftUI player prototype | `[~]` | Recovered into the repository; requires Xcode build and simulator regression |
| Local MP3 playback | `[~]` | Code expects `PULSE_Midnight_Dreams_Original.mp3`; binary is not committed |
| FFT spectrum analyzer | `[~]` | vDSP implementation added; must be compiled, profiled, and visually tuned |
| 48 frequency bands | `[~]` | Implemented in code; verify response against quiet/loud sections |
| Music provider research | `[x]` | See `MUSIC_SOURCE_INTEGRATIONS.md`; research only, no provider integrated |
| Local verification checklist | `[x]` | See `LOCAL_TEST_PLAN.md` |
| Architecture separation | `[ ]` | Player code still largely lives in `ContentView` |
| Automated tests | `[ ]` | No analyzer or player tests added yet |
| Reels production workflow | `[ ]` | OBS selected; capture/edit/publishing workflow not finalized |

## P0 — Unblock and validate the current prototype

These are the next tasks before adding more product complexity.

- [ ] **P0 — Restore the audio asset**
  - Recover `PULSE_Midnight_Dreams_Original.mp3` from the retained ZIP.
  - Add it to the Xcode app target and Copy Bundle Resources.
  - Decide whether the demo track can be committed under its license; otherwise document the local asset setup and keep it out of Git.
  - Acceptance: the app finds the resource and local playback starts.

- [ ] **P0 — Build in the current Xcode**
  - Open `Pulse.xcodeproj` using the user's installed Xcode version.
  - Resolve project-format, SDK, Swift, and deployment-target issues only when confirmed by actual compiler output.
  - Acceptance: clean simulator build with no compile errors.

- [ ] **P0 — Playback regression**
  - Verify play, pause, seek, elapsed/total time, skip ±15 seconds, end-of-track, and replay.
  - Verify playback remains available if spectrum analyzer initialization fails.
  - Acceptance: all controls work reliably on simulator and, ideally, a physical iPhone.

- [ ] **P0 — Validate the FFT visualizer**
  - Compare at least three different track sections, including quiet and loud passages.
  - Confirm frequency bars change according to the source material and remain stable while paused.
  - Check seek-while-paused and resume behavior.
  - Tune gain, dB range, smoothing, band count, and visual height from observed results.
  - Acceptance: clearly different sections produce meaningfully different spectral shapes without jitter or obvious lag.

- [ ] **P0 — Performance and correctness pass**
  - Profile CPU, memory, and UI responsiveness on a physical device.
  - Check analyzer queue behavior during rapid seeking and playback toggles.
  - Confirm the FFT window and frequency-bin mapping behave correctly at the MP3 sample rate.
  - Acceptance: no audible playback glitches, UI stalls, or analyzer crashes during a normal listening session.

## P1 — Make the audio/player architecture maintainable

- [ ] **P1 — Extract playback service**
  - Introduce an `AudioPlaybackService` responsible for loading, playing, pausing, seeking, duration, and playback position.
  - Keep AVFoundation details out of SwiftUI views.
  - Acceptance: player UI can be driven through a small, testable playback interface.

- [ ] **P1 — Introduce PlayerViewModel**
  - Move playback state and user commands out of `ContentView`.
  - Expose track presentation, elapsed time, duration, isPlaying, loading, and error state.
  - Acceptance: `ContentView` focuses on layout and user interaction.

- [ ] **P1 — Isolate spectrum analysis**
  - Define a provider-neutral spectrum output model.
  - Keep file decoding/FFT implementation behind an analyzer interface.
  - Add cancellation or stale-result protection when playback position changes quickly.
  - Acceptance: UI consumes normalized band data without knowing FFT implementation details.

- [ ] **P1 — Extract reusable visual components**
  - `BeatWaveformView` / spectrum renderer.
  - Playback controls.
  - Progress/seek control.
  - Track artwork and metadata.
  - Acceptance: components are reusable and independently previewable.

- [ ] **P1 — Design system**
  - Centralize dark background, purple/blue gradients, typography, spacing, radii, and glow tokens.
  - Define pressed, disabled, loading, and error states.
  - Acceptance: visual changes can be made consistently from shared tokens.

- [ ] **P1 — Player UX polish**
  - Add loading and missing-track states.
  - Add graceful analyzer failure behavior.
  - Improve accessibility labels, Dynamic Type considerations, and contrast.
  - Review layout across supported iPhone sizes.
  - Acceptance: no blank or confusing UI states.

## P2 — Make the visualizer the PULSE signature

- [ ] **P2 — Beat/onset detection research**
  - Evaluate spectral flux and low-frequency energy changes to estimate musical attacks.
  - Keep beat detection distinct from FFT spectrum analysis.
  - Acceptance: prototype can identify likely transient moments on the demo track.

- [ ] **P2 — Beat-reactive animation**
  - Use detected transients to create short, intentional accents in the bars/glow.
  - Preserve the frequency shape between beats; avoid a continuously pulsing generic animation.
  - Acceptance: visible accents align with audible attacks when reviewed side by side.

- [ ] **P2 — Visualizer styles**
  - Explore spectrum bars, mirrored spectrum, waveform, circular spectrum, and a minimal ambient mode.
  - Keep one signature style as the default.
  - Acceptance: styles are selectable without duplicating audio-analysis code.

- [ ] **P2 — Rendering polish**
  - Tune bar spacing, rounded corners, gradients, glow, easing, and frame rate.
  - Add reduced-motion behavior and avoid unnecessary redraw work.
  - Acceptance: polished 60-fps-feeling motion on supported devices, validated by profiling rather than assumed.

- [ ] **P2 — Track artwork experience**
  - Support artwork supplied by local metadata or future catalog providers.
  - Define fallback artwork for tracks without artwork.
  - Acceptance: artwork loading never blocks playback.

## P3 — Music library and provider integrations

- [ ] **P3 — Provider-neutral music models**
  - Define track, artist, album, playlist, artwork, and source identifiers.
  - Represent catalog availability separately from playable/analyzable local audio.
  - Acceptance: UI does not depend on a specific music provider's model types.

- [ ] **P3 — Apple MusicKit feasibility spike**
  - Add MusicKit authorization flow.
  - Search catalog and show track/artist/album results.
  - Validate subscription and playback behavior on a real device/account.
  - Document exactly which metadata and playback states are available.
  - Acceptance: user can authorize and browse catalog content; no promise of protected-stream PCM access.

- [ ] **P3 — Apple Music playback decision**
  - Prototype MusicKit playback separately from local AVAudioPlayer.
  - Confirm supported controls, entitlement/subscription behavior, and app review requirements.
  - Decide whether provider playback can coexist with the PULSE visualizer without implying unsupported audio analysis.
  - Acceptance: written architecture decision before production implementation.

- [ ] **P3 — Spotify integration decision**
  - Consider App Remote for metadata and remote controls only.
  - Review current Spotify developer terms and eligibility before implementation.
  - Do not build FFT visualization from Spotify playback or extract Spotify audio.
  - Acceptance: integrate only if it adds a compliant, useful user experience.

- [ ] **P3 — YouTube integration decision**
  - Consider official embedded playback only if video discovery is a real product need.
  - Do not extract or download audio streams.
  - Acceptance: no implementation unless an embedded-video use case is approved.

## P4 — Quality, release, and operations

- [ ] **P4 — Unit tests for spectrum analysis**
  - Generate deterministic sine waves at known frequencies.
  - Verify strongest energy lands in expected frequency bands.
  - Cover silence, low amplitude, stereo input, and short/end-of-file buffers.
  - Acceptance: tests run reliably and catch incorrect band mapping.

- [ ] **P4 — Player tests**
  - Test state transitions, seeking boundaries, end-of-track, and analyzer failure.
  - Acceptance: core player behavior is covered independently of visual snapshots.

- [ ] **P4 — UI previews and snapshot review**
  - Add previews for player states and reusable components.
  - Capture representative simulator screenshots for visual review.
  - Acceptance: design regressions are easy to spot.

- [ ] **P4 — CI**
  - Add an Xcode build workflow on GitHub Actions using a compatible macOS/Xcode runner.
  - Run tests when available.
  - Keep signing credentials and secrets out of the repository.
  - Acceptance: PRs receive a build result automatically.

- [ ] **P4 — App identity**
  - Finalize app icon, launch experience, display name, bundle identifier, and versioning.
  - Review privacy disclosures and required usage descriptions for any future permissions.
  - Acceptance: release-ready identity and metadata.

- [ ] **P4 — Release readiness**
  - Validate on supported iOS versions and physical devices.
  - Review crash handling, accessibility, privacy, licensing, and App Store requirements.
  - Acceptance: release checklist completed before distribution.

## P5 — Creator profile and Reels workflow

The social profile is part of the project distribution strategy, but it should not block core app engineering.

- [ ] **P5 — Define visual identity for the creator profile**
  - Mix of polished product demos, code/engineering moments, and short technical explainers.
  - English-first captions and on-screen text.
  - Acceptance: reusable visual template and profile bio.

- [ ] **P5 — OBS capture scene**
  - Prepare simulator/device capture layout, clean window framing, and optional code/editor scene.
  - Set a repeatable vertical-video canvas and safe areas.
  - Acceptance: one-click repeatable capture setup.

- [ ] **P5 — Reel #1: PULSE reveal**
  - Hook, product interaction, close-up of the spectrum responding to the track, and concise ending.
  - Capture only behavior that has actually been implemented and tested.
  - Acceptance: one edited vertical demo ready for review.

- [ ] **P5 — Reusable Reel production checklist**
  - Idea → feature scope → implementation → simulator verification → OBS capture → edit → English caption → publish.
  - Acceptance: repeatable workflow for future features.

## Decisions and constraints to preserve

- The first reliable audio source is a local MP3 that PULSE owns or is licensed to use.
- Apple MusicKit is the leading candidate for future native catalog discovery, not a guaranteed source of PCM buffers for FFT.
- Spotify App Remote is not an audio-stream source for PULSE's analyzer.
- YouTube must be used through its official embedded player; no audio extraction.
- Keep the original ZIP until the MP3 asset has been safely recovered and verified.
- Do not mark work as complete merely because code was committed; require an Xcode build and relevant manual/automated verification.

## Change log

- 2026-11-30 — Created the initial product and engineering backlog from the PULSE project decisions and current PR scope.
