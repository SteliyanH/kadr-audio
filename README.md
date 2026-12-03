# KadrAudio

[![CI](https://github.com/SteliyanH/kadr-audio/actions/workflows/ci.yml/badge.svg)](https://github.com/SteliyanH/kadr-audio/actions/workflows/ci.yml)
[![Swift versions](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FSteliyanH%2Fkadr-audio%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/SteliyanH/kadr-audio)
[![Platforms](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2FSteliyanH%2Fkadr-audio%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/SteliyanH/kadr-audio)
[![License](https://img.shields.io/badge/License-Apache%202.0-green.svg)](LICENSE)
[![Sponsor](https://img.shields.io/badge/Sponsor-Buy%20me%20a%20coffee-FFDD00?logo=buymeacoffee&logoColor=black)](https://buymeacoffee.com/steliyanh)

**Music-library integration for [Kadr](https://github.com/SteliyanH/kadr) — resolve the user's own music into kadr `AudioTrack`s, and say something useful about the large part of a library that cannot be used.**

**[API documentation →](https://swiftpackageindex.com/SteliyanH/kadr-audio/documentation)**  ·  built and hosted by the Swift Package Index for every release.

KadrAudio bridges `MediaPlayer` to kadr's audio surface. It lives in its own package because kadr core is AVFoundation-only by policy — the same reason `Photos` lives in [kadr-photos](https://github.com/SteliyanH/kadr-photos). A package is justified by a dependency, not by a topic.

## The thing worth knowing first

**Most of a typical music library cannot be exported into a video.** Apple Music tracks are DRM-protected: `MPMediaItem.assetURL` is `nil` for anything from a subscription, and no API turns one into a file. Only music the user owns — purchased, or imported themselves — exposes a URL.

A consumer that does not know this ships a picker where nearly everything the user taps fails, with nothing useful said. This package makes that case explicit in two ways:

```swift
// Offer only what will actually work
let usable = try MusicLibrary.usableSongs()

// Or resolve and handle the refusal properly
do {
    let track = try MusicLibrary.audioTrack(for: picked)
    video = video.audio { track.volume(0.4).ducking(0.2) }
} catch let error as MusicLibraryError {
    // "Songs from Apple Music are protected and can't be exported.
    //  Music you own or imported yourself will work."
    show(error.localizedDescription, error.recoverySuggestion)
}
```

The error text names the reason rather than suggesting a retry, because retrying with another Apple Music track fails identically.

## Audio that is actually audible

**A fresh iOS app gets the `.soloAmbient` session category, which obeys the ring/silent switch.** So a user with a muted phone opens a video editor and the preview is silent, with nothing on screen explaining why. Nothing in the kadr family configured this before v0.2, which means every consumer had the bug.

```swift
try AudioSession.configure(.preview)   // audible with the phone muted
try AudioSession.activate()            // takes audio focus — do this when the preview appears
// ...
try AudioSession.deactivate()          // lets the user's music resume
```

Configuration and activation are separate calls on purpose. Activation takes audio focus from other apps, so a host that activates at launch silences the user's music for as long as the app is open.

Interruptions are a stream:

```swift
for await interruption in AudioSession.interruptions {
    switch interruption {
    case .began: player.pause()
    case .ended(let shouldResume) where shouldResume: player.play()
    case .ended: break
    }
}
```

`shouldResume` is the system's opinion, not a formality. Ignoring it is how an app ends up talking over a phone call.

## Voiceover

```swift
let recorder = VoiceoverRecorder()
guard await VoiceoverRecorder.requestAuthorization() else { return }

try recorder.start()                     // session configured, latency measured
// ... the performer speaks against the preview ...
let take = try recorder.stop()

video = video.audio { take.audioTrack(startingAt: previewTime) }
```

**The latency correction is the point.** A voiceover is performed against playback: the performer reacts to audio that already left the device late, and their voice arrives at the input late again. Both delays land in the recording.

Wired headphones add a couple of milliseconds. **Bluetooth adds 150–200 ms** — several frames at 30 fps, and unmistakable on a lip-sync. `audioTrack(startingAt:)` places the take earlier by exactly the latency measured when recording began.

Measured at `start()` rather than at construction, because plugging in AirPods between the two changes the answer by two orders of magnitude.

**Required Info.plist key:** `NSMicrophoneUsageDescription`.

## Loudness, now in kadr

> **Moved into kadr 1.5.** `Loudness`, `LoudnessMeasurement`, `AudioFile`,
> `AudioFileInfo`, `AudioFileError` and `AudioTrack.normalized(from:to:)` are part
> of kadr itself now, with the same API. kadr's version designs its filters for
> each sample rate (this package used the 48 kHz ones everywhere, which reads
> 44.1 kHz audio about 0.2 dB loud) and streams the file instead of holding every
> sample. The names here are deprecated aliases of kadr's, so existing code keeps
> compiling with a warning; they go in 0.9.

Every social platform normalises on upload — Instagram, TikTok and YouTube all target roughly **−14 LUFS**. A composition mixed by ear is re-levelled *after* publishing, usually downward and unevenly across clips mixed at different times. Measuring first is the only way to control what the platform does rather than discover it.

```swift
let measured = try await Loudness.measure(url: musicURL)
let track = AudioTrack(url: musicURL).normalized(from: measured, to: .social)
```

`measure(url:)` reads every sample, in chunks, so it costs about what decoding the file costs. Measure once and keep the result — that is why `normalized(from:to:)` takes a measurement rather than making one. `Loudness.integrated(samples:sampleRate:channels:)` is the pure arithmetic underneath, if you already have samples.

Implemented per **ITU-R BS.1770-4**: K-weighting, 400 ms blocks at 75% overlap, absolute gate at −70 LUFS and a relative gate 10 LU below, and checked against EBU Tech 3341's conformance signals.

`Loudness.integrated` takes samples rather than a URL on purpose — it is pure arithmetic, so it is testable anywhere, and the caller decides when to pay for reading a five-minute file.

**Gain above 1.0 raises peaks as well as loudness**, and nothing here limits them, so a very quiet source pushed to −14 LUFS may clip. Platforms normalise downward far more often than upward, so the common direction is the safe one.

## Importing an audio file

A picker returns a URL, and a content-type filter is a guess — `.audio` admits files with no decodable audio track, and a user can rename anything.

```swift
let track = try await AudioFile.audioTrack(for: pickedURL)
// throws: "“holiday.mov” doesn't contain any audio."
//         "Pick a music or voice file — a video file won't work here."
```

One asset load turns a silent failure at export into a sentence at import.

## Before recording

```swift
if AudioSession.recordingWouldCapturePlayback {
    // On the speaker the microphone hears the playback too, so the take
    // arrives with the backing track already in it.
}
```

## Quick Start

<!-- readme-snippets: skip -->
```swift
.package(url: "https://github.com/SteliyanH/kadr-audio.git", .upToNextMinor(from: "0.7.3")),
```

Add `KadrAudio` to your target's dependencies. `Kadr` is pulled in transitively — any 1.x from 1.0.0.

> **Use `.upToNextMinor`, not `from:`.** `from:` means `.upToNextMajor`, and SwiftPM does not special-case `0.x` — so `from: "0.7.0"` would accept every future 0.x release including breaking ones.

**Required Info.plist key:** `NSAppleMusicUsageDescription`. Without it, requesting authorization terminates the app.

## Platforms

iOS 17+ and visionOS 1+.

macOS 14 is declared in the manifest so the package resolves against kadr and can be tested in CI, but `MusicLibrary`, `AudioSession` and `VoiceoverRecorder` are iOS and visionOS only. What works on a Mac is the part that needs neither MediaPlayer nor `AVAudioSession`: `Loudness`, `AudioFile`, `AudioSessionPolicy`, `MusicAttribution` and `RecordingLatency`.

tvOS and watchOS are not supported.

## Roadmap

See [ROADMAP.md](ROADMAP.md). The planned surface has shipped — music library, audio session, voiceover, loudness, file import and attribution — v1.0 is next.

## The kadr ecosystem

| Package | Purpose |
|---|---|
| [`kadr`](https://github.com/SteliyanH/kadr) | The engine. Declarative video composition and export — clips, tracks, transitions, filters, overlays, keyframe animation. |
| [`kadr-ui`](https://github.com/SteliyanH/kadr-ui) | SwiftUI components — preview, timeline, inspector, overlay host, keyframe editor. |
| [`kadr-persistence`](https://github.com/SteliyanH/kadr-persistence) | Save a composition to a file and open it again. |
| [`kadr-audio`](https://github.com/SteliyanH/kadr-audio) | Music library, voiceover recording, LUFS loudness. |
| [`kadr-captions`](https://github.com/SteliyanH/kadr-captions) | SRT, VTT, iTT, ASS and SSA parsing and authoring. |
| [`kadr-photos`](https://github.com/SteliyanH/kadr-photos) | Photos library integration. |

And a reference application: [**Kadr Studio**](https://github.com/SteliyanH/kadr-reels-studio), a short-form vertical video editor built on all six.

## License

Apache-2.0. See [LICENSE](LICENSE).

Contributions are accepted under the [Contributor License Agreement](CLA.md), which is signed once and covers all future contributions. It does not transfer ownership — you keep the copyright in your work.
