import Foundation
import Testing
@testable import TouchTune

private func line(_ extra: String = "", app: String = "com.apple.Music", playing: Bool = true) -> Data {
    Data(#"{"type":"data","diff":false,"payload":{"title":"Song","artist":"A","bundleIdentifier":"\#(app)","playing":\#(playing),"durationMicros":120000000,"elapsedTimeMicros":30000000,"timestampEpochMicros":1000000000000\#(extra)}}"#.utf8)
}

private let start = Date(timeIntervalSince1970: 1_000_000)

@Test func positionMovesWhilePlaying() throws {
    let track = try #require(Track.parse(line()))
    #expect(track.elapsed(at: start) == 30)
    #expect(track.elapsed(at: start + 10) == 40)
    #expect(track.elapsed(at: start + 500) == 120) // never past the end
    #expect(track.elapsed(at: start - 5) == 30)
}

@Test func positionStaysWhilePaused() throws {
    #expect(try #require(Track.parse(line(playing: false))).elapsed(at: start + 10) == 30)
}

@Test func followsPlaybackRate() throws {
    #expect(try #require(Track.parse(line(#","playbackRate":2"#))).elapsed(at: start + 10) == 50)
}

@Test func readsArtwork() throws {
    #expect(try #require(Track.parse(line(#","artworkData":"AQID""#))).artworkData == Data([1, 2, 3]))
}

@Test func ignoresOtherAppsAndEmptyLines() {
    #expect(Track.parse(line(app: "com.apple.Safari")) == nil)
    #expect(Track.parse(Data(#"{"type":"data","diff":false,"payload":{}}"#.utf8)) == nil)
}

@Test func liveRadioHasNoDuration() throws {
    let track = try #require(Track.parse(Data(#"{"payload":{"title":"R","bundleIdentifier":"com.apple.Music","playing":true}}"#.utf8)))
    #expect(track.duration == nil)
    #expect(track.elapsed() == 0)
}

@Test func formatsTimes() {
    #expect(Track.clock(92.9) == "1:32")
    #expect(Track.clock(3661) == "1:01:01")
}
