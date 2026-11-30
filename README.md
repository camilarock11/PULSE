# PULSE

A modern music player prototype built with **SwiftUI** and **AVFoundation**, with a custom animated waveform and a dark purple/blue visual identity.

## Current implementation

- Native SwiftUI player screen.
- Local MP3 playback using `AVAudioPlayer`.
- Play/pause, seek slider, elapsed and total time.
- 15-second skip forward and backward.
- Playback metering via `AVAudioPlayer.isMeteringEnabled`.
- Animated Canvas waveform whose overall amplitude reacts to the audio meter.

> **Visualization note:** the current waveform is not an FFT spectrum. Its bar pattern is procedurally animated and scaled by the player's average audio level. A later iteration will replace this with frequency-band data using AVAudioEngine and Accelerate/vDSP.

## Tech stack

| Technology | Purpose |
| --- | --- |
| SwiftUI | Interface and animation |
| AVFoundation | Local audio playback and metering |
| Canvas / TimelineView | Custom waveform rendering |
| Accelerate / vDSP | Planned FFT processing |

## Repository layout

```text
Pulse/
├── Pulse/
│   ├── Assets.xcassets/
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

## Next engineering milestone

Replace the procedural waveform with a real-time spectrum:
- Capture audio buffers with AVAudioEngine.
- Apply an FFT using Accelerate/vDSP.
- Aggregate FFT bins into perceptual frequency bands.
- Drive the SwiftUI waveform from normalized band amplitudes.

## License and audio

Use only audio you own or are licensed to distribute. Do not add commercial tracks to the repository without permission.

---

**PULSE — Beyond the code.**
