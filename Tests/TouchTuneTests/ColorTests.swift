import AppKit
import Testing
@testable import TouchTune

private let red = SIMD3(0.9, 0.1, 0.1), blue = SIMD3(0.1, 0.2, 0.9), orange = SIMD3(1, 0.5, 0), black = SIMD3(0.0, 0, 0), grey = SIMD3(0.5, 0.5, 0.5)

private func mix(_ parts: (SIMD3<Double>, Int)...) throws -> (r: Double, g: Double, b: Double) {
    let c = try #require(CoverColor.mix(parts.flatMap { Array(repeating: $0.0, count: $0.1) }))
    return (c.redComponent, c.greenComponent, c.blueComponent)
}

@Test func singleColorStaysTheSame() throws {
    let c = try mix((red, 100))
    #expect(abs(c.r - 0.9) < 0.02 && abs(c.g - 0.1) < 0.02 && abs(c.b - 0.1) < 0.02)
}

@Test func twoColorsMixIntoOne() throws {
    let c = try mix((red, 50), (blue, 50)) // purple
    #expect(c.r > c.g + 0.2 && c.b > c.g + 0.2)
}

@Test func blackBackgroundDoesNotHideTheColor() throws {
    let c = try mix((black, 70), (orange, 30))
    #expect(c.r > 0.5 && c.r > c.b + 0.4)
}

@Test func greyCoverStaysGrey() throws {
    let c = try mix((grey, 100))
    #expect(abs(c.r - c.g) < 0.01 && abs(c.g - c.b) < 0.01)
}

@Test func blackCoverIsStillVisible() throws {
    #expect(try mix((black, 100)).r > 0.3)
}

@Test func unreadableCoverGivesNothing() {
    #expect(CoverColor.color(of: Data([1, 2, 3])) == nil)
    #expect(CoverColor.mix([]) == nil)
}

@Test func hexRoundTrip() {
    #expect(NSColor(hex: "#0A84FF")?.hex == "#0A84FF")
    #expect(NSColor(hex: "nope") == nil)
}

@Test func lightColorsGetBlackText() {
    #expect(NSColor(hex: "#FFFFFF")!.isLight && NSColor(hex: "#FFCC00")!.isLight)
    #expect(!NSColor(hex: Settings.defaultColor)!.isLight && !NSColor(hex: "#0A84FF")!.isLight)
}

@Test func followsTheMacLanguage() {
    #expect(Language.automatic(["zh-Hans-FR", "fr-FR"]) == .zh)
    #expect(Language.automatic(["de-DE", "ru-RU"]) == .ru)
    #expect(Language.automatic(["de-DE"]) == .en)
}
