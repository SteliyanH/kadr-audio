import Kadr

// kadr 1.5 moved loudness measurement and audio-file checks into kadr itself, with
// the same API, filters designed for each sample rate (these used the 48 kHz ones at
// every rate, which reads 44.1 kHz audio about 0.2 dB loud) and a streaming reader.
//
// These aliases keep code written against kadr-audio compiling, with a warning, for
// one minor release. They name the very same types as kadr's, so code that imports
// both modules isn't ambiguous. Removed in 0.9.

@available(*, deprecated, message: "Moved into kadr 1.5: use Loudness from Kadr. This alias goes in kadr-audio 0.9.")
public typealias Loudness = Kadr.Loudness

@available(*, deprecated, message: "Moved into kadr 1.5: use LoudnessMeasurement from Kadr. This alias goes in kadr-audio 0.9.")
public typealias LoudnessMeasurement = Kadr.LoudnessMeasurement

@available(*, deprecated, message: "Moved into kadr 1.5: use AudioFile from Kadr. This alias goes in kadr-audio 0.9.")
public typealias AudioFile = Kadr.AudioFile

@available(*, deprecated, message: "Moved into kadr 1.5: use AudioFileInfo from Kadr. This alias goes in kadr-audio 0.9.")
public typealias AudioFileInfo = Kadr.AudioFileInfo

@available(*, deprecated, message: "Moved into kadr 1.5: use AudioFileError from Kadr. This alias goes in kadr-audio 0.9.")
public typealias AudioFileError = Kadr.AudioFileError
