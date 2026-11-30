# PULSE local verification checklist

This checklist is for the next Xcode session. No build or simulator run has been performed by the remote repository update.

## Before running

- [ ] Open `Pulse.xcodeproj` in the intended Xcode version.
- [ ] Add `PULSE_Midnight_Dreams_Original.mp3` to the app target from the retained ZIP.
- [ ] Confirm the file is included in the app bundle / Copy Bundle Resources.
- [ ] Select an iPhone simulator or a physical iPhone and build.

## Playback regression

- [ ] The player screen opens without a crash.
- [ ] Play starts the local track and changes the control to pause.
- [ ] Pause stops playback and freezes the visualizer.
- [ ] The elapsed-time label advances while playing.
- [ ] The seek slider moves playback to the selected position.
- [ ] The 15-second skip controls clamp correctly at the beginning and end.
- [ ] Playback can restart from the beginning after reaching the end.

## FFT visualizer

- [ ] Start playback in a quiet section and observe the lower-amplitude bars.
- [ ] Seek to a louder / denser section and check that the bars change shape.
- [ ] Compare different sections: the bars should not repeat a single smooth travelling wave.
- [ ] Pause playback and confirm the current spectrum remains visible without continuing to animate.
- [ ] Seek while paused, resume, and confirm the spectrum catches up to the new position.
- [ ] Confirm UI interaction remains responsive while the analyzer reads and processes PCM windows.

## What the current implementation measures

The analyzer reads a 4,096-frame PCM window from the local MP3 around the playback head, applies a Hann window, runs a real FFT using Accelerate/vDSP, and maps the magnitudes into 48 logarithmic frequency bands. Analysis runs on a dedicated serial background queue and the UI smooths successive band values.

This is an analysis of the local track's decoded PCM content. It is not microphone input, system-output capture, or access to protected streaming audio.

## If something fails

- If playback is silent or the player reports that the MP3 is missing, re-check target membership and the exact resource name.
- If playback works but the visualizer stays near its baseline, inspect the analyzer initialization and file decoding in the Xcode console.
- If the project does not open or build, capture the exact Xcode error and the Xcode version before changing project settings.
