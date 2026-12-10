import Foundation
import Kadr
import KadrAudio
import Testing

/// kadr 1.5 moved loudness into kadr. With both modules imported, the moved names must
/// still resolve, to kadr's types, rather than be ambiguous.
struct MovedToKadrTests {
    @Test func movedNamesResolveWithBothModulesImported() {
        let measured = LoudnessMeasurement(integratedLUFS: -20, isSilent: false)
        let gain = Loudness.gain(from: measured, to: .social)
        #expect(abs(gain - pow(10, 6.0 / 20)) < 1e-12)
        let track = AudioTrack(url: URL(fileURLWithPath: "/tmp/m.m4a")).normalized(from: measured, to: .social)
        #expect(abs(track.volumeLevel - gain) < 1e-12)
        let error: AudioFileError = .empty(fileName: "x")
        #expect(error.errorDescription != nil)
        let info: AudioFileInfo? = nil
        #expect(info == nil)
        #expect(type(of: AudioFile.self) == type(of: Kadr.AudioFile.self))
    }
}
