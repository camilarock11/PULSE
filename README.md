# PULSE

A modern music player concept built with **SwiftUI**, **AVFoundation**, and **Accelerate**.

PULSE is a creative iOS development project exploring native music playback, reactive audio visualization, motion design, and polished interface details.

> **Project status:** In development. The first SwiftUI player prototype and local MP3 playback have been tested in the iOS Simulator. Real-time FFT visualization is planned and is not yet implemented.

## Current features

- Dark, purple-and-blue visual identity
- SwiftUI player interface
- Local MP3 playback with AVAudioPlayer
- Play and pause controls
- Seek slider and elapsed/total time
- 15-second skip forward and backward
- Animated Canvas waveform (currently a visual animation, not yet frequency-driven)

## Planned

- AVAudioEngine-based audio processing
- FFT analysis with Accelerate/vDSP
- Frequency-band visualization
- More polished artwork, transitions, and interaction details
- Screen recordings and implementation demos

## Tech stack

| Technology | Purpose |
| --- | --- |
| SwiftUI | Native interface and animations |
| AVFoundation | Audio playback and audio session |
| Accelerate / vDSP | Planned FFT and signal processing |
| Canvas / TimelineView | Custom waveform rendering |
| Xcode | Development and simulator |

## Project structure

The repository is being organized as the project evolves. The intended source layout is:

```text
Pulse/
├── App/
│   └── PulseApp.swift
├── Features/
│   └── Player/
│       ├── Views/
│       ├── Components/
│       ├── Models/
│       └── ViewModels/
├── Audio/
│   └── AudioAnalyzer.swift
├── DesignSystem/
├── Resources/
└── Shaders/
```

The checked-in project files will be added from the working Xcode project. This repository currently starts with documentation and project conventions; it does not yet contain the local Xcode project or Swift source files.

## Getting started

1. Clone this repository.
2. Open the `Pulse.xcodeproj` in Xcode once the project files have been added.
3. Add your own licensed audio asset to the app target.
4. Build and run on an iOS Simulator.

## Audio asset note

Do not commit copyrighted music without permission. The demo track is an original generated asset kept separately from this initial repository setup.

## Development

- Keep UI code, audio processing, and reusable design tokens separated.
- Prefer small, focused Swift types and components.
- Document whether a visualizer is simulated or driven by actual audio data.
- Validate playback, seeking, and app lifecycle behavior in the simulator.

---

**PULSE — Beyond the code.**
