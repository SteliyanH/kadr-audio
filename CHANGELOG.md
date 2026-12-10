# Changelog

All notable changes to KadrAudio will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

## [0.8.0] - 2026-12-10

Requires kadr 1.5.

### Changed

- **Loudness and audio-file checks moved into kadr 1.5.** `Loudness`,
  `LoudnessMeasurement`, `AudioFile`, `AudioFileInfo` and `AudioFileError` are
  now deprecated aliases of kadr's types, and `AudioTrack.normalized(from:to:)`
  comes from kadr. The API is the same, so code keeps compiling, with a
  deprecation warning, and importing both modules isn't ambiguous: the aliases
  name kadr's very types. kadr's version designs its K-weighting for each sample
  rate (this package used the 48 kHz filters at every rate, which reads a 1 kHz
  tone at 44.1 kHz 0.21 dB loud, outside EBU Tech 3341's ±0.1 dB) and streams
  the file instead of holding every sample. The aliases go in 0.9.

## [0.7.3] - 2026-12-03

### Changed

- **Requires kadr below 1.5.** kadr 1.5 moves `Loudness`, `LoudnessMeasurement`,
  `AudioFile`, `AudioFileInfo`, `AudioFileError` and
  `AudioTrack.normalized(from:to:)` into kadr itself. With kadr 1.5 and this
  package imported in one file, those names would be ambiguous and the file
  wouldn't compile. Capping kadr makes the package manager say so instead. To use
  kadr 1.5, move to kadr-audio 0.8, which keeps these names as aliases of kadr's.

## [0.7.2] - 2026-11-27

### Changed

- **The manifest declares Swift tools 6.2**, the version kadr requires. It
  said 6.0, which no toolchain could honour: kadr cannot be built before
  Xcode 26. Nothing changes for anyone already building.
- **A test keeps `KadrAudio.version` current.** It fails when the string
  doesn't match the newest release in this file. kadr-photos' equivalent
  said `0.1.0-dev` for eleven releases.

## [0.7.1] - 2026-11-18

Documentation release: the hosted docs are published for the first time.

### Fixed

- **The hosted documentation was never published.** The Swift Package Index
  builds it with `xcodebuild docbuild -scheme KadrAudio`, but the package was
  named `kadr-audio`, so Xcode's only scheme was `kadr-audio`. Every
  documentation build failed with "does not contain a scheme named KadrAudio",
  and the README's documentation link was a 404. The package is now named
  `KadrAudio`, like every sibling. Dependents are unaffected:
  `.product(name: "KadrAudio", package: "kadr-audio")` matches the package by
  its URL. The documentation appears with the next release.

- **The first README example did not compile.** It called
  `video.music(track.volume(0.4).ducking(0.2))`, and kadr has never had
  `Video.music(_:)`. It is now `video.audio { track.volume(0.4).ducking(0.2) }`.
  `MusicLibrary.audioTrack(for:)`'s doc comment had the same call.

- **README facts.** The kadr range said 0.20 where it is any 1.x; the roadmap
  line listed loudness, which shipped in v0.4.0, as a future candidate; "tvOS
  is excluded outright" was not true, since an undeclared platform still builds;
  the macOS note now names which types exist there; and the two usage-description
  keys were called entitlements, which they are not.

- **`KadrAudio.version` said `0.6.1`** through the 0.7.0 release. It now
  matches the tag.

### Changed

- **Every README code block compiles, and CI keeps it that way.**
  `Tools/readme-snippets.sh` copies each block into
  `Examples/ReadmeSnippets.swift`, which the new `KadrAudioExamples` target
  (not a product) compiles, and CI fails if the copy is stale. The snippets are
  iOS code, so CI's iOS step is now a `swift build` for iOS, which builds every
  target where `xcodebuild -scheme kadr-audio` built only the library.

- **CI builds the documentation the way the Swift Package Index does**, so a
  broken documentation build fails here rather than as a 404 on the website.

## [0.7.0] - 2026-08-28

Adopts kadr 1.0.

### Changed

- **kadr floor raised to `1.0.0`, pinned with `from:`** rather than
  `.upToNextMinor`. No API change here — kadr 1.0 is a stability commitment with
  no code in it.

  The pin style is the substantive part. While kadr was pre-1.0 every adapter had
  to pin `.upToNextMinor`, because SwiftPM's `from:` does not special-case `0.x`
  and would have accepted breaking minors. That meant each adapter accepted
  exactly *one* kadr minor, so the family had to move in lockstep — and when it
  drifted, no single kadr version satisfied them all and an app depending on the
  family had no resolvable graph. `from: "1.0.0"` ends that: every adapter now
  accepts all of `1.x`.

  58 tests pass unchanged against kadr 1.0.

## [0.6.1] - 2026-08-27

**The iOS slice did not compile.** Found by building it for the first time,
before freezing the package at 1.0.

### Fixed

- **A non-Sendable capture in `AudioSession.interruptions`.** The observer token
  from `addObserver(forName:)` is `any NSObjectProtocol`, which is not `Sendable`,
  so capturing it to remove it later fails under Swift 6. Rewritten on
  `NotificationCenter.notifications(named:)`, which owns its own lifetime and
  ends with the task.

- **`allowBluetooth` → `allowBluetoothHFP`**, deprecated since iOS 8. HFP is the
  profile carrying a microphone, which is the entire reason a recording session
  allows Bluetooth.

### Changed

- **CI now builds for iOS.** `swift test` runs on macOS, where every
  `#if os(iOS)` body is excluded — **295 of this package's 1084 source lines**,
  including all of `MusicLibrary`, `AudioSession` and `VoiceoverRecorder`.

  So the platform this package exists for went unbuilt through six releases, and
  did not compile. Fifty-eight passing tests said nothing about it, because none
  of them could reach the code.

  A package whose primary platform is never compiled by CI is not tested,
  whatever the test count says.

## [0.6.0] - 2026-08-27

Closes the gap that made v0.4.0's headline feature unreachable.

### Added

- **`Loudness.measure(url:)`** — integrated loudness of a file.

  v0.4.0 shipped `integrated(samples:sampleRate:channels:)` and described reading
  samples out of an asset as "a separate, thin step". **That step did not exist.**
  A consumer wanting to normalise a music track had to write an `AVAssetReader`
  loop themselves, which is most of the work and none of the interesting part —
  and a doc comment referenced `Loudness.measure(url:)` as though it were already
  there.

  Decodes to 48 kHz, which is what the BS.1770 K-weighting coefficients are
  specified at, so measuring a file carries no sample-rate approximation. Throws
  `AudioFileError`, so a failure names the file rather than surfacing an
  AVFoundation code.

- **A DocC catalogue.** `.spi.yml` has named `KadrAudio` as a documentation
  target since v0.1.0 while no catalogue existed, so the Swift Package Index had
  nothing to build but symbols. Every sibling package has one.

  It leads with the three things a consumer needs before anything else: most of a
  music library cannot be exported, a fresh app silences your preview, and a
  Bluetooth voiceover lands late.

### Tests

56 → 58.

## [0.5.0] - 2026-08-27

The three smaller additions, closing kadr-audio's planned surface.

### Added

- **`AudioFile.inspect(_:)` and `AudioFile.audioTrack(for:)`** — check a file
  before it reaches a composition.

  A file picker returns a URL and a content-type filter is a guess: `.audio`
  admits files with no decodable audio track, and a user can rename anything.
  Handing such a URL to `AudioTrack` produces a composition that exports silently
  wrong, or fails deep inside AVFoundation with an error naming neither the file
  nor the problem. The reference app hand-rolls exactly this today — a
  `fileImporter` with a guessed type list and no validation.

  `AudioFileError` names the file and, for the common case of a video picked in an
  audio picker, says so.

- **`MusicAttribution`** — a credit line from a library item, and a `TextOverlay`
  for it.

  Returns `nil` rather than a dangling `" — "` when both fields are missing, and
  treats whitespace-only metadata as missing. Library items with neither title nor
  artist are common enough that this is not a theoretical case.

- **`AudioSession.currentRoute` and `recordingWouldCapturePlayback`.**

  On the built-in speaker the microphone hears the playback too, so a voiceover
  recorded there arrives with the backing track already in it — and no amount of
  latency compensation fixes that. A host can suggest headphones before a take
  rather than after listening to a ruined one.

### Tests

41 → 56.

## [0.4.0] - 2026-08-27

Loudness measurement and normalisation, per ITU-R BS.1770-4.

### Added

- **`Loudness.integrated(samples:sampleRate:channels:)`** — integrated loudness in
  LUFS. K-weighting (high shelf then high pass), 400 ms blocks at 75% overlap, an
  absolute gate at −70 LUFS and a relative gate 10 LU below what survives it.

  Takes samples rather than a URL, deliberately. It is pure arithmetic, so it is
  testable on any platform — and reading every sample of a five-minute track is a
  cost the caller should choose to pay rather than have hidden inside a modifier.

- **`Loudness.Target`** — `.social` (−14), `.podcast` (−16), `.broadcast` (−23,
  EBU R128), or a custom value.

- **`Loudness.gain(from:to:)`** and **`AudioTrack.normalized(from:to:)`.**

### Notes

- **Why this matters:** every social platform normalises on upload. A composition
  mixed by ear is re-levelled after publishing, usually downward and unevenly
  across clips mixed at different times. Measuring first is the only way to
  control the outcome rather than discover it.
- **A gain above 1.0 raises peaks as well as loudness** and nothing here limits
  them, so a very quiet source pushed to −14 LUFS may clip. Documented rather than
  silently prevented, because the caller may know the source has headroom.
- **Silence returns a gain of 1.0.** Multiplying silence by anything is still
  silence, and the naive calculation asks for an enormous boost.
- The BS.1770 K-weighting coefficients are specified at 48 kHz and are applied
  directly. That is exact for 48 kHz material and an approximation elsewhere —
  small for the 44.1 kHz most consumer audio arrives at, and what most
  implementations do, but an approximation, and the source says so.

## [0.3.0] - 2026-08-27

Voiceover recording, with the latency correction that makes it usable.

### Added

- **`VoiceoverRecorder`** — permission, session configuration, recording, and a
  take that knows where it belongs on the timeline.

  `AVAudioRecorder` is a handful of lines and free from Apple. What this absorbs
  is the tedious part: asking for the microphone, configuring the session for
  ``AudioSessionPolicy/voiceover``, and correcting the timing.

- **`RecordingLatency`** — the arithmetic behind that correction.

  A voiceover is performed *against* playback. The performer reacts to audio that
  already left the device late, and their voice arrives at the input late again,
  so the take is behind the picture by the sum. Wired headphones add a couple of
  milliseconds; **Bluetooth adds 150–200 ms**, which is several frames at 30 fps
  and unmistakable on a lip-sync.

  Latency is measured when `start()` is called, not at construction — plugging in
  AirPods between the two changes the answer by two orders of magnitude.

- **`Voiceover.audioTrack(startingAt:)`** — places the take earlier by the
  measured latency, clamped at zero so a take started in the first few frames
  does not land at a negative time.

- **`VoiceoverError` conforming to `LocalizedError`**, matching the rest of the
  package.

### Notes

- `RecordingLatency` is a separate type for the same reason `AudioSessionPolicy`
  is: the arithmetic is what deserves testing, and `AVAudioSession` cannot be read
  off a device. Splitting them gives the part that matters coverage on the macOS
  host CI runs.
- ``RecordingLatency/isPerceptible(_:)`` uses one frame at 30 fps as the
  threshold, so a host can warn that a wired connection gives a better take.
  Compensation shifts a recording into alignment; it cannot undo what the
  performer heard while performing.
- Mono, because a voice is not stereo and the file is half the size.

## [0.2.0] - 2026-08-27

Audio session management. Closes a defect that was live in every consumer.

### Added

- **`AudioSession`** — configure, activate, deactivate, and observe interruptions.

  **The bug this fixes:** nothing in the kadr family touched `AVAudioSession`, so
  a host app got whatever session it happened to be in — `.soloAmbient` for a
  fresh app. That category obeys the ring/silent switch, so a muted phone meant a
  silent preview with nothing on screen explaining why. Video playback is expected
  to ignore that switch, which is why every video app you have used does.

  Two further consequences of having no session: an interruption stopped playback
  and nothing resumed it, and starting a preview stopped the user's music without
  anyone deciding it should.

- **`AudioSessionPolicy`** — `.preview`, `.voiceover`, `.ambient`, or a custom
  combination of input, sharing and silent-switch behaviour.

  Split from `AudioSession` deliberately. Choosing a category and options is where
  the decisions live and is worth testing; `AVAudioSession` cannot be exercised off
  a device at all. The policy is pure and available on every platform, so it has
  coverage. Applying it is a thin call that does not.

- **`AudioSession.interruptions`** — an `AsyncStream`, carrying the system's
  `shouldResume` opinion rather than discarding it. Ignoring that flag is how an
  app ends up talking over a phone call.

### Notes

- Configuration and activation are separate calls. Activation takes audio focus,
  so a host that activates at launch silences the user's music for as long as the
  app is open; one that activates when a preview appears behaves well.
- `deactivate(notifyOthers:)` defaults to `true`, which lets a paused music app
  resume. Leaving it stopped with no way back reads as the app being broken.

## [0.1.0] - 2026-08-27

First release. Music-library resolution for kadr.

### Added

- **`MusicLibrary.audioTrack(for:)`** — resolves an `MPMediaItem` into a kadr
  `AudioTrack`, or throws a `MusicLibraryError` explaining why it cannot.
- **`MusicLibrary.usableSongs()`** — the songs that can actually be exported,
  filtered by `assetURL`. Presenting the unfiltered library is the mistake this
  exists to prevent.
- **`MusicLibrary.isAuthorized` / `requestAuthorization()`** — the latter returns
  the status rather than a `Bool`, because `.denied` and `.restricted` need
  different interfaces: one is fixable in Settings, the other is not fixable by
  the user at all.
- **`MusicLibraryError` conforming to `LocalizedError`.** The wording carries the
  weight here: the failure a user hits most often is an Apple Music track, which
  is not their fault and cannot be fixed by retrying. The recovery text names the
  reason instead of suggesting they try again, because trying again with another
  subscription track fails identically.

### Notes

- **Most of a typical music library cannot be used.** Apple Music tracks are
  DRM-protected and expose no `assetURL`, and no API produces one. Only music the
  user owns is exportable. This is the single most important thing a consumer
  needs to know, so it leads the README rather than sitting in a footnote.
- macOS is declared in the manifest so the package resolves against kadr and can
  be tested in CI, but MediaPlayer's types are unavailable there and the surface
  is guarded with `#if os(iOS) || os(visionOS)` — `canImport(MediaPlayer)` is
  true on macOS and would have compiled to a wall of unavailability errors.
- tvOS is excluded outright: `MPMediaPickerController` does not exist there.
