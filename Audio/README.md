# Audio

Audio playback and analysis components.

## Current implementation

- Local playback remains in `Pulse/ContentView.swift` using `AVAudioPlayer`.
- `Pulse/Audio/AudioSpectrumAnalyzer.swift` reads a centered 4,096-frame PCM window from the same bundled audio file near the current playback position.
- Accelerate/vDSP applies a Hann window and real FFT, then aggregates magnitudes into 48 logarithmically spaced frequency bands.
- Stereo channels are downmixed for analysis, and the player smooths consecutive band values and renders them as independent bars in SwiftUI Canvas.

## Important boundary

The analyzer reads the local source file. It does not capture system output and cannot inspect protected audio from Apple Music, Spotify, or an embedded YouTube player. Catalog providers and analyzable local PCM audio are separate capabilities.

## Next improvements

- Profile file decoding and FFT work on a physical device, especially with longer or compressed audio files.
- Add deterministic analyzer tests with generated sine waves at known frequencies.
- Consider an AVAudioEngine-based playback pipeline if live output-buffer analysis becomes a product requirement.
