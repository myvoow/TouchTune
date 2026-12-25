import AppKit
import ServiceManagement
import TouchBarPrivate

@MainActor final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let player = Player()
    private let mixWatcher = MixWatcher()
    private var musicBar: MusicBar?
    private var status: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard TBPAvailable() else {
            let alert = NSAlert()
            alert.messageText = Strings.unavailable
            alert.informativeText = Strings.unavailableDetail
            NSApp.activate()
            alert.runModal()
            return NSApp.terminate(nil)
        }

        let status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: "TouchTune")
        status.menu = NSMenu()
        status.menu?.delegate = self
        self.status = status

        let musicBar = MusicBar(player: player)
        self.musicBar = musicBar
        player.onChange = { musicBar.update($0) }

        // Fake song, for screenshots and tests without music. One cover can follow, or two to see a mix: --demo a.png b.png
        if let demo = CommandLine.arguments.firstIndex(of: "--demo") {
            let covers = CommandLine.arguments.dropFirst(demo + 1).prefix { !$0.hasPrefix("-") }
            showDemo(covers: Array(covers), on: musicBar)
        } else {
            mixWatcher.onEvent = { musicBar.handle($0) }
            player.start()
            mixWatcher.start()
            // Opens the bar without waiting for a touch.
            if CommandLine.arguments.contains("--show") { musicBar.show() }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        player.stop()
        mixWatcher.stop()
        musicBar?.remove()
    }

    private func showDemo(covers: [String], on bar: MusicBar) {
        let first = Player.demo(cover: covers.first)
        bar.update(first)
        bar.show()
        guard covers.count > 1 else { return }
        Task {
            try? await Task.sleep(for: .seconds(2))
            var second = Player.demo(cover: covers[1])
            (second.title, second.artist, second.elapsedTimeMicros) = ("Digital Love", "Daft Punk", 0)
            second.timestampEpochMicros = Date.now.timeIntervalSince1970 * 1e6
            bar.play(from: first, to: NextSong(title: second.title, artist: second.artist, duration: second.duration, artworkData: second.artworkData), duration: 4)
            try? await Task.sleep(for: .seconds(2))
            // Like macOS, the song first and its cover later.
            var early = second
            early.artworkData = nil
            bar.update(early)
            try? await Task.sleep(for: .seconds(1.7))
            bar.update(second)
        }
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()
        let song = player.track.map { [$0.title, $0.artist].compactMap { $0 }.joined(separator: " · ") }
        menu.addItem(withTitle: song ?? Strings.nothingPlaying, action: nil, keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: Strings.show, action: #selector(showBar), keyEquivalent: "").target = self
        menu.addItem(withTitle: Strings.barColor, action: nil, keyEquivalent: "").submenu = colorMenu()
        menu.addItem(withTitle: Strings.language, action: nil, keyEquivalent: "").submenu = languageMenu()
        let login = menu.addItem(withTitle: Strings.login, action: #selector(toggleLogin), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(.separator())
        menu.addItem(withTitle: Strings.quit, action: #selector(NSApplication.terminate), keyEquivalent: "q")
    }

    // MARK: color

    private func colorMenu() -> NSMenu {
        let menu = NSMenu(), current = Settings.color.hex
        add(Strings.coverColor, to: menu, #selector(useCoverColor), on: Settings.usesCoverColor)
        menu.addItem(.separator())
        let presets = [(Strings.pink, Settings.defaultColor), (Strings.red, "#FF3B30"), (Strings.orange, "#FF9500"), (Strings.yellow, "#FFCC00"),
                       (Strings.green, "#34C759"), (Strings.blue, "#0A84FF"), (Strings.purple, "#AF52DE"), (Strings.white, "#FFFFFF")]
        for (name, hex) in presets {
            add(name, to: menu, #selector(pickColor), on: !Settings.usesCoverColor && hex == current, value: hex).image = swatch(hex)
        }
        menu.addItem(.separator())
        let isOther = !presets.contains { $0.1 == current }
        let other = add(Strings.otherColor, to: menu, #selector(openColorPanel), on: !Settings.usesCoverColor && isOther)
        if isOther { other.image = swatch(current) }
        return menu
    }

    private func swatch(_ hex: String) -> NSImage {
        NSImage(size: NSSize(width: 14, height: 14), flipped: false) { area in
            NSColor(hex: hex)?.setFill()
            NSBezierPath(ovalIn: area.insetBy(dx: 1, dy: 1)).fill()
            NSColor.separatorColor.setStroke()
            NSBezierPath(ovalIn: area.insetBy(dx: 1, dy: 1)).stroke()
            return true
        }
    }

    private func use(_ color: NSColor) {
        Settings.color = color
        Settings.usesCoverColor = false
        musicBar?.refresh()
    }

    @objc private func useCoverColor() {
        Settings.usesCoverColor.toggle()
        musicBar?.refresh()
    }

    @objc private func pickColor(_ item: NSMenuItem) {
        if let color = (item.representedObject as? String).flatMap(NSColor.init(hex:)) { use(color) }
    }

    @objc private func openColorPanel() {
        let panel = NSColorPanel.shared
        panel.setTarget(nil) // setting the color below must not count as a choice
        panel.showsAlpha = false
        panel.color = Settings.color
        panel.setTarget(self)
        panel.setAction(#selector(panelChanged))
        NSApp.activate()
        panel.makeKeyAndOrderFront(nil)
    }

    @objc private func panelChanged(_ panel: NSColorPanel) { use(panel.color) }

    // MARK: language

    private func languageMenu() -> NSMenu {
        let menu = NSMenu()
        add(Strings.automatic, to: menu, #selector(pickLanguage), on: Settings.language == nil)
        menu.addItem(.separator())
        for language in Language.allCases {
            add(language.name, to: menu, #selector(pickLanguage), on: Settings.language == language, value: language.rawValue)
        }
        return menu
    }

    @objc private func pickLanguage(_ item: NSMenuItem) {
        Settings.language = (item.representedObject as? String).flatMap(Language.init)
        musicBar?.refresh()
    }

    @discardableResult
    private func add(_ title: String, to menu: NSMenu, _ action: Selector, on: Bool, value: String? = nil) -> NSMenuItem {
        let item = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        item.target = self
        item.state = on ? .on : .off
        item.representedObject = value
        return item
    }

    @objc private func showBar() { musicBar?.show() }

    @objc private func toggleLogin() {
        let app = SMAppService.mainApp
        do { try app.status == .enabled ? app.unregister() : app.register() } catch { NSAlert(error: error).runModal() }
    }
}

let delegate = MainActor.assumeIsolated { AppDelegate() }
NSApplication.shared.delegate = delegate
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()
