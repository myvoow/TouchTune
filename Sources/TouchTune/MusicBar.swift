import AppKit
import ImageIO
import TouchBarPrivate

/// The full bar, and the note in the Control Strip that opens it.
@MainActor final class MusicBar: NSObject, NSTouchBarDelegate {
    private static let tray = NSTouchBarItem.Identifier("com.myvo.TouchTune.tray")
    private static let song = NSTouchBarItem.Identifier("com.myvo.TouchTune.song")
    private static let controls = NSTouchBarItem.Identifier("com.myvo.TouchTune.controls")

    private let player: Player
    private let bar = NSTouchBar()
    private let trayItem = NSCustomTouchBarItem(identifier: MusicBar.tray)
    private let songView = SongView()
    private let openButton = NSButton()
    private let previousButton = NSButton()
    private let playButton = NSButton()
    private let nextButton = NSButton()
    private var track: Track?
    private var coverColor: NSColor?
    private var timer: Timer?
    private var cover: Data?
    private var coverTimeout: Task<Void, Never>?
    private var mix: Mix?
    private var mixEnd: Task<Void, Never>?

    init(player: Player) {
        self.player = player
        super.init()

        songView.progress.onSeek = { [player] in player.seek(to: $0) }

        for (button, action) in [(openButton, #selector(show)), (previousButton, #selector(goBack)),
                                 (playButton, #selector(toggle)), (nextButton, #selector(goForward))] {
            button.bezelStyle = .rounded
            button.imagePosition = .imageOnly
            button.target = self
            button.action = action
        }

        bar.delegate = self
        bar.defaultItemIdentifiers = [Self.song, Self.controls]

        trayItem.view = openButton
        TBPAddToControlStrip(trayItem)
        refresh()
    }

    func update(_ track: Track?) {
        let isNewSong = track?.title != self.track?.title || track?.artist != self.track?.artist
        // macOS sends a new song 1 to 2 s before its cover: until then, keep the one on screen.
        let isMissingCover = track != nil && track?.artworkData == nil
        if isNewSong || !isMissingCover { coverTimeout?.cancel() }
        if isNewSong, isMissingCover, mix == nil {
            coverTimeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(3))
                if !Task.isCancelled { self?.setCover(nil) }
            }
        }
        let cover = track?.artworkData ?? (track == nil ? nil : isNewSong ? mix?.nextCover ?? self.track?.artworkData : self.track?.artworkData)
        self.track = track
        setCover(cover)
        if let mix {
            // The system switches to the new song in the middle of the mix.
            if isNewSong { mix.incoming = track }
            if track?.playing != true { endMix() }
        } else if isNewSong {
            songView.fade()
        }
        refresh()
    }

    private func setCover(_ data: Data?) {
        track?.artworkData = data
        guard data != cover else { return }
        cover = data
        coverColor = data.flatMap(CoverColor.color(of:))
        if mix == nil { songView.fade() }
        refresh()
    }

    // MARK: AutoMix

    func handle(_ event: MixParser.Event) {
        switch event {
        case .cancelled: endMix()
        case let .start(next, duration):
            let start = Date.now
            guard let outgoing = track, canAnimate else { return }
            Task {
                guard let song = await player.song(number: next) else { return }
                // Already on the new song, or paused: too late to start.
                if track?.title == outgoing.title, track?.playing == true { play(from: outgoing, to: song, duration: duration, start: start) }
            }
        }
    }

    func play(from outgoing: Track, to next: NextSong, duration: Double, start: Date = .now) {
        let from = MixSong(title: outgoing.title, artist: outgoing.artist, duration: outgoing.duration,
                           cover: Self.image(outgoing.artworkData), color: songView.progress.color)
        let nextColor = Settings.usesCoverColor ? next.artworkData.flatMap(CoverColor.color(of:)) ?? Settings.color : Settings.color
        let to = MixSong(title: next.title, artist: next.artist, duration: next.duration, cover: Self.image(next.artworkData), color: nextColor)
        let mix = Mix(from: from, to: to, outgoing: outgoing, duration: duration, start: start)
        mix.nextCover = next.artworkData
        self.mix = mix
        songView.play(mix)
        mixEnd?.cancel()
        mixEnd = Task { [weak self] in
            try? await Task.sleep(for: .seconds(mix.end.timeIntervalSinceNow))
            if !Task.isCancelled { self?.endMix(softly: mix.incoming == nil) }
        }
    }

    /// The animation ends on what is under it, so there is nothing to soften unless it is cut short.
    private func endMix(softly: Bool = true) {
        guard mix != nil else { return }
        mix = nil
        mixEnd?.cancel()
        if softly { songView.fade() }
        songView.endMix()
    }

    private var canAnimate: Bool {
        if #available(macOS 26, *) { bar.isVisible && !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion } else { false }
    }

    private static func image(_ artwork: Data?) -> NSImage {
        // Reduced once and well: covers are up to 20 times larger than their place.
        if let source = artwork.flatMap({ CGImageSourceCreateWithData($0 as CFData, nil) }),
           let small = CGImageSourceCreateThumbnailAtIndex(source, 0, [
               kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceThumbnailMaxPixelSize: 60,
           ] as CFDictionary) {
            return NSImage(cgImage: small, size: NSSize(width: small.width / 2, height: small.height / 2))
        }
        return NSImage(systemSymbolName: "music.note", accessibilityDescription: nil)!
    }

    /// Applies the song and the settings.
    func refresh() {
        songView.progress.track = track
        songView.progress.color = Settings.usesCoverColor ? coverColor ?? Settings.color : Settings.color
        songView.cover.image = Self.image(track?.artworkData)
        let playing = track?.playing == true
        openButton.image = NSImage(systemSymbolName: "music.note", accessibilityDescription: Strings.open)
        previousButton.image = NSImage(systemSymbolName: "backward.fill", accessibilityDescription: Strings.previous)
        playButton.image = NSImage(systemSymbolName: playing ? "pause.fill" : "play.fill", accessibilityDescription: playing ? Strings.pause : Strings.play)
        nextButton.image = NSImage(systemSymbolName: "forward.fill", accessibilityDescription: Strings.next)
        [previousButton, playButton, nextButton].forEach { $0.isEnabled = track != nil }

        timer?.invalidate()
        guard playing else { return }
        timer = .scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { if let self, self.bar.isVisible { self.songView.progress.needsDisplay = true } }
        }
    }

    @objc func show() { TBPPresent(bar, Self.tray) }

    func remove() {
        TBPDismiss(bar)
        TBPRemoveFromControlStrip(trayItem)
    }

    func touchBar(_ touchBar: NSTouchBar, makeItemForIdentifier identifier: NSTouchBarItem.Identifier) -> NSTouchBarItem? {
        let item = NSCustomTouchBarItem(identifier: identifier)
        switch identifier {
        case Self.song: item.view = songView
        case Self.controls:
            let stack = NSStackView(views: [previousButton, playButton, nextButton])
            stack.spacing = 6
            item.view = stack
        default: return nil
        }
        return item
    }

    @objc private func goBack() { player.send(.previous) }
    @objc private func toggle() { player.send(.toggle) }
    @objc private func goForward() { player.send(.next) }
}
