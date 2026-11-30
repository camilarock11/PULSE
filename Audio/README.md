# Audio

Audio playback and analysis components belong here.

Planned responsibilities:
- Audio player orchestration and lifecycle.
- AVAudioEngine graph configuration.
- FFT processing with Accelerate/vDSP.
- Publishing normalized frequency-band values to the UI.

Keep audio processing independent from SwiftUI views. Do not label a simulated waveform as real-time frequency analysis.
