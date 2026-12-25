import AppKit
import Testing
@testable import TouchTune

@MainActor @Test func menuWorksInEveryLanguage() throws {
    defer { Settings.language = nil; Settings.usesCoverColor = false; Settings.color = NSColor(hex: Settings.defaultColor)! }
    let app = AppDelegate(), menu = NSMenu()
    var seen: Set<String> = []
    for language in Language.allCases {
        Settings.language = language
        app.menuNeedsUpdate(menu)
        let submenus = menu.items.compactMap(\.submenu)
        #expect(submenus.count == 2)
        #expect(submenus[1].items.first { $0.state == .on }?.title == language.name)
        for item in submenus.flatMap(\.items) where !item.isSeparatorItem { #expect(app.responds(to: item.action)) }
        seen.insert(submenus[0].items[0].title)
    }
    #expect(seen.count == 4)

    // Cover color, then a fixed color: only one is ticked at a time.
    Settings.usesCoverColor = true
    app.menuNeedsUpdate(menu)
    var colors = try #require(menu.items.compactMap(\.submenu).first)
    #expect(colors.items.filter { $0.state == .on }.count == 1 && colors.items[0].state == .on)
    let blue = try #require(colors.items.first { $0.representedObject as? String == "#0A84FF" })
    app.perform(blue.action, with: blue)
    #expect(Settings.color.hex == "#0A84FF" && !Settings.usesCoverColor)
    app.menuNeedsUpdate(menu)
    colors = try #require(menu.items.compactMap(\.submenu).first)
    #expect(colors.items.filter { $0.state == .on }.map { $0.representedObject as? String } == ["#0A84FF"])
}
