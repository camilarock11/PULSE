# Audio

Audio playback and analysis components.

## Current implementation

- Local playback remains in `Pulse/ContentView.swift` using `AVAudioPlayer`.
- `Pulse/Audio/AudioSpectrumAnalyzer.swift` reads a centered 4,096-frame PCM window of PCM frames from the same bundled audio file near the current playback position.
- Accelerate/vDSP applies a Hann window and real FFT, then aggregates magnitudes into 48 logarithmically spaced frequency bands.
- The player smooths consecutive band values and renders them as independent bars in SwiftUI Canvas.

## Important boundary

The analyzer reads the local source file. It does not capture system output and cannot inspect protected audio from Apple Music, Spotify, or an embedded YouTube player. Catalog providers and analyzable local PCM audio are separate capabilities.

## Next improvements

- Move spectrum extraction off the main actor if profiling shows file decoding or FFT work affecting UI responsiveness.
- Add deterministic analyzer tests with generated sine waves at known frequencies.
- Consider an AVAudioEngine-based playback pipeline if live output-buffer analysis becomes a product requirement.
