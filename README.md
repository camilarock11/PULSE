# PULSE

A modern music player prototype built with **SwiftUI** and **AVFoundation**, with a custom animated waveform and a dark purple/blue visual identity.

## Current implementation

- Native SwiftUI player screen.
- Local MP3 playback using `AVAudioPlayer`.
- Play/pause, seek slider, elapsed and total time.
- 15-second skip forward and backward.
- Local-track spectrum analysis using Accelerate/vDSP FFT.
- 48 logarithmically spaced frequency bands that drive the Canvas visualizer.
- Smoothed spectrum updates synchronized to the local player's current playback position.

> **Visualization note:** the visualizer now analyzes PCM windows from the bundled local audio file at the current playback position. It is a genuine frequency-band FFT of the track content, not a capture of system output or protected streaming audio.

## Tech stack

| Technology | Purpose |
| --- | --- |
| SwiftUI | Interface and animation |
| AVFoundation | Local audio playback and PCM file decoding |
| Canvas / TimelineView | Custom waveform rendering |
| Accelerate / vDSP | Windowing, FFT and frequency-band analysis |

## Repository layout

```text
Pulse/
├── Pulse/
│   ├── Assets.xcassets/
│   ├── Audio/
│   │   └── AudioSpectrumAnalyzer.swift
│   ├── MyApp.swift
│   └── ContentView.swift
├── Pulse.xcodeproj/
└── README.md
```

## Run the project

1. Open `Pulse.xcodeproj` in Xcode.
2. Add `PULSE_Midnight_Dreams_Original.mp3` to the `Pulse` app target (Copy items if needed).
3. Confirm the MP3 appears in **Build Phases → Copy Bundle Resources**.
4. Select an iPhone Simulator and run.

The player looks for a bundled resource named `PULSE_Midnight_Dreams_Original.mp3`. The MP3 binary is not included in this repository snapshot yet; the uploaded source ZIP contains it, but the GitHub integration used for this change only supports writing UTF-8 text files. **Keep the original ZIP as a backup** until the audio asset has been uploaded separately.

## Music provider research

See [Music source integrations](docs/MUSIC_SOURCE_INTEGRATIONS.md) for the evaluated Apple MusicKit, Spotify, and YouTube options, their playback boundaries, and the proposed provider architecture.

## Product backlog

The living product and engineering backlog is maintained in [docs/PRODUCT_BACKLOG.md](docs/PRODUCT_BACKLOG.md). It tracks priorities, implementation status, validation requirements, music-provider decisions, release work, and the Reels production workflow. Update it as scope or status changes; code is only marked complete after Xcode verification.

## Pull request conventions

All PRs must follow the [title and numbering convention](docs/PULL_REQUEST_CONVENTIONS.md). GitHub Actions validates the `MAJOR|MINOR|PATCH - Descriptive title - XX` format and checks that the suffix matches the actual PR number. The repository must also require the `Validate PR title` status check on `main` to block merges when validation fails.

A pull request template is available at `.github/pull_request_template.md`.

## Next Xcode session

Use the [local verification checklist](docs/LOCAL_TEST_PLAN.md) to test playback, seeking, and the FFT visualizer after adding the MP3 resource to the app target.

## Audio visualization architecture

`Pulse/Audio/AudioSpectrumAnalyzer.swift` reads a short PCM window from the local track around the current playback position, applies a Hann window, runs a real FFT with Accelerate/vDSP, and aggregates the result into 48 logarithmically spaced frequency bands. The player smooths those values before drawing the bars in SwiftUI Canvas.

This approach keeps the current `AVAudioPlayer` playback path intact while making the visualizer respond to the actual local track. It does not analyze protected Apple Music or Spotify streams. A future `AVAudioEngine` playback pipeline can be evaluated separately if we need live output-buffer analysis.

## License and audio

Use only audio you own or are licensed to distribute. Do not add commercial tracks to the repository without permission.

---

**PULSE — Beyond the code.**
