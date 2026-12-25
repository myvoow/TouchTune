import Testing
@testable import TouchTune

// Lines copied from Music's log on macOS 26.7.5.
private let setup = ["|2026-12-25 05:22:25.976+0100 mus:XXXXXXXXX 47 🟩 ┃┃┠──􀉘 ITEM TRANSITION SETUP      41476 => 41478",
                     "|2026-12-25 05:22:25.976+0100 mus:XXXXXXXXX 47 🟩 ┃┃┃   ╲╭ type: 􀜍  Smart Transition",
                     "|2026-12-25 05:22:25.976+0100 mus:XXXXXXXXX 47 🟩 ┃┃┃    | transition duration: 4.14"]
private let start = "|2026-12-25 05:23:30.744+0100 mus:XXXXXXXXX 46 🟩 ┃┃┠──􀉘 ITEM TRANSITION START      41476 => 41478"
private let cancelled = "|2026-12-25 05:23:55.538+0100 mus:XXXXXXXXX 46 🟧┃┃┃┠──􀉘 ITEM TRANSITION CANCELLED  41476 => 41478"

@Test func mixStartsWithItsDuration() {
    var parser = MixParser()
    for line in setup { #expect(parser.read(line) == nil) }
    #expect(parser.read(start) == .start(next: "41478", duration: 4.14))
}

@Test func cancelledMixDoesNotStart() {
    var parser = MixParser()
    for line in setup { _ = parser.read(line) }
    #expect(parser.read(cancelled) == .cancelled)
    #expect(parser.read(start) == nil)
}

@Test func startWithoutSetupIsIgnored() {
    var parser = MixParser()
    #expect(parser.read(start) == nil)
    #expect(parser.read("ITEM TRANSITION PIVOT      41476 => 41478") == nil)
}
