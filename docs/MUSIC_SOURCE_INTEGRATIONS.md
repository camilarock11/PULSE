# Music source integrations

This document records the product and technical options considered for bringing a larger music catalog into PULSE.

## Short answer

Yes, PULSE can integrate with music services, but an API that exposes a music catalog does not automatically give the app unrestricted access to the underlying audio stream.

For a native iOS experience, **Apple MusicKit is the strongest first candidate** for catalog discovery, a user's Apple Music library, and playback. Spotify and YouTube can be integrated in narrower ways, with important playback and policy boundaries.

## Provider comparison

| Provider | What PULSE can integrate | What it does not provide |
| --- | --- | --- |
| Apple Music / MusicKit | Search and browse the Apple Music catalog; access personalized library features with user authorization; play catalog items for eligible users | Do not assume MusicKit exposes decoded PCM buffers that PULSE can feed into its own FFT visualizer |
| Spotify iOS SDK / App Remote | Authorize the user, read current-track/player metadata, and send playback commands to the installed Spotify app | It does not hand PULSE Spotify's audio stream; playback is performed by the Spotify app |
| YouTube IFrame Player | Embed and control an official YouTube player in a web view; show/play videos inline | It is not a music-stream API and does not provide a downloadable audio stream for PULSE's own player or FFT pipeline |
| Local / bundled audio | Full control over files that PULSE owns or is licensed to use; compatible with AVFoundation and our own audio analysis pipeline | We must obtain and distribute the audio lawfully |

## Apple MusicKit — recommended first catalog integration

Apple documents MusicKit as the way to discover and fetch Apple Music content, including artists, albums, playlists, charts, and personalized features such as a user's library, recommendations, and recently played history. The user must authorize access, and playback is tied to Apple Music's playback/subscription model.

This is the most natural route if the product goal is to let users browse a real catalog inside a native iOS app.

**Important architecture boundary:** MusicKit provides catalog and playback APIs, but our current FFT plan is based on processing audio buffers that PULSE can access. We must not assume protected Apple Music playback can be tapped as raw PCM by AVAudioEngine. Until Apple's documented APIs explicitly support the exact analysis use case, treat MusicKit playback and our own FFT input as separate capabilities.

Official references:
- [Apple MusicKit](https://developer.apple.com/documentation/musickit)
- [Apple Music API](https://developer.apple.com/documentation/applemusicapi/)
- [Apple audio and music overview](https://developer.apple.com/documentation/technologyoverviews/audio-and-music)

## Spotify — useful companion integration, not our audio engine

Spotify's iOS SDK uses App Remote to interact with the Spotify app installed on the device. PULSE can request authorization, read player state and track metadata, and send playback commands. The Spotify app remains responsible for playback, networking, and caching.

That means Spotify is a possible **remote-control / now-playing integration**, not a source of PCM audio for PULSE's own AVAudioEngine/FFT visualizer.

Spotify's developer documentation also sets important restrictions: streaming integrations cannot be commercial without approval, Spotify content must remain in its original form, and Spotify recordings must not be synchronized with visual media. Because PULSE's differentiator is a visualizer synchronized to audio, we should not build that feature on top of Spotify playback.

Official references:
- [Spotify iOS SDK](https://developer.spotify.com/documentation/ios)
- [Spotify iOS SDK getting started](https://developer.spotify.com/documentation/ios/getting-started)
- [Spotify developer policy notes in the iOS guide](https://developer.spotify.com/documentation/ios/getting-started)

## YouTube — embedded video, not a music library backend

YouTube's official IFrame Player API can embed and control a video player, including inline playback on iOS. The YouTube Data API can search for videos, channels, and playlists and return metadata.

This can support a future feature that opens or embeds a YouTube video, but it does not turn YouTube into a source of audio files for PULSE's native player. We should use the official embedded player and must not extract or download audio streams.

Official references:
- [YouTube IFrame Player API](https://developers.google.com/youtube/iframe_api_reference)
- [Embed YouTube videos in iOS applications](https://developers.google.com/youtube/data/guides/ios_youtube_helper)
- [YouTube Data API](https://developers.google.com/youtube/data)

## Proposed PULSE architecture

Keep the source/catalog layer separate from the audio-analysis layer:

```text
Music Catalog / Library
├── AppleMusicCatalogProvider (future)
├── SpotifyRemoteProvider (optional; metadata + remote controls)
└── YouTubeEmbeddedPlayer (optional; official embedded video)

Playback
├── LocalAudioPlayer (current AVAudioPlayer prototype)
└── MusicKitPlayback (future; Apple Music playback)

Visualization
└── AudioAnalyzer
    ├── Input: audio buffers PULSE is authorized and technically able to analyze
    ├── FFT: Accelerate / vDSP
    └── Output: normalized frequency bands for SwiftUI Canvas
```

The provider layer must not promise that every provider can feed the visualizer. A catalog item, a remote playback session, an embedded video, and an analyzable local audio buffer are different capabilities.

## Suggested implementation order

1. Finish the local-audio FFT visualizer using the original PULSE demo track.
2. Define provider-neutral models for track metadata and source identity.
3. Add Apple MusicKit catalog search and authorization as a separate feature.
4. Add Apple Music playback only after validating subscription, authorization, and user experience.
5. Consider Spotify App Remote as an optional companion feature for metadata and remote controls, not for FFT.
6. Consider YouTube only if an embedded video experience is actually useful.

## Current status

No Spotify, Apple Music, or YouTube integration has been implemented. The current PULSE prototype plays its bundled local MP3 with AVAudioPlayer. This document is an architecture decision record, not a claim that provider playback or FFT integration is already working.
