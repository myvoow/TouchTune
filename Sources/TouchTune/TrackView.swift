import AppKit

/// Title, artist and times over a progress bar. Slide a finger on it to move in the song.
final class TrackView: NSView {
    var track: Track? { didSet { needsDisplay = true } }
    var color = Settings.color { didSet { needsDisplay = true } }
    var onSeek: (Double) -> Void = { _ in }
    private var scrub: Double?

    override init(frame: NSRect) {
        super.init(frame: frame)
        allowedTouchTypes = .direct
    }

    required init?(coder: NSCoder) { nil }

    override var intrinsicContentSize: NSSize { NSSize(width: NSView.noIntrinsicMetric, height: 30) }

    override func draw(_ dirtyRect: NSRect) {
        NSBezierPath(roundedRect: bounds, xRadius: 6, yRadius: 6).addClip()
        let position = scrub ?? track?.elapsed() ?? 0
        let edge = track?.duration.map { bounds.width * position / $0 } ?? 0
        // The text is drawn once per side of the edge, so it stays readable on light colors too.
        draw(from: 0, to: edge, background: color, text: color.isLight ? .black : .white, position)
        draw(from: edge, to: bounds.width, background: NSColor(white: 0.16, alpha: 1), text: .white, position)
        if scrub != nil {
            NSColor.white.setFill()
            NSRect(x: min(max(0, edge - 1), bounds.width - 2), y: 0, width: 2, height: bounds.height).fill()
        }
    }

    private func draw(from start: CGFloat, to end: CGFloat, background: NSColor, text color: NSColor, _ position: Double) {
        guard end > start else { return }
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        let area = NSRect(x: start, y: 0, width: end - start, height: bounds.height)
        area.clip()
        background.setFill()
        area.fill()

        (track.map { SongLabel(title: $0.title, artist: $0.artist, position: position, duration: $0.duration) }
            ?? SongLabel(title: nil, artist: Strings.nothingPlaying, position: 0, duration: nil)).draw(in: bounds, color: color)
    }

    // MARK: touch

    override func touchesBegan(with event: NSEvent) { move(event) }
    override func touchesMoved(with event: NSEvent) { move(event) }
    override func touchesCancelled(with event: NSEvent) { scrub = nil; needsDisplay = true }
    override func touchesEnded(with event: NSEvent) {
        if let scrub { onSeek(scrub) }
        scrub = nil
        needsDisplay = true
    }

    private func move(_ event: NSEvent) {
        guard let duration = track?.duration, bounds.width > 0,
              let touch = event.touches(matching: .touching, in: self).first else { return }
        scrub = min(max(0, touch.location(in: self).x / bounds.width), 1) * duration
        needsDisplay = true
    }
}

extension NSColor {
    /// True when black text reads better than white on this color.
    var isLight: Bool {
        guard let c = usingColorSpace(.sRGB) else { return false }
        return CoverColor.lab(SIMD3(c.redComponent, c.greenComponent, c.blueComponent)).l > 0.72
    }
}

/// Title and artist on the left, times on the right.
struct SongLabel: Equatable {
    let title, artist, times: String?

    init(title: String?, artist: String?, position: Double, duration: Double?) {
        (self.title, self.artist) = (title, artist)
        times = duration.map { "\(Track.clock(min(position, $0))) / \(Track.clock($0))" }
    }

    func draw(in bounds: NSRect, color: NSColor) {
        var area = bounds.insetBy(dx: 10, dy: 0)
        if let times {
            let text = NSAttributedString(string: times, attributes: [
                .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .regular), .foregroundColor: color.withAlphaComponent(0.85),
            ])
            let width = ceil(text.size().width)
            draw(text, in: NSRect(x: area.maxX - width, y: 0, width: width + 1, height: bounds.height))
            area.size.width -= width + 12
        }
        let text = NSMutableAttributedString(string: title ?? "", attributes: [.font: NSFont.systemFont(ofSize: 13, weight: .semibold), .foregroundColor: color])
        if let artist, !artist.isEmpty {
            text.append(NSAttributedString(string: (title == nil ? "" : "  ") + artist, attributes: [
                .font: NSFont.systemFont(ofSize: 13), .foregroundColor: color.withAlphaComponent(0.75),
            ]))
        }
        draw(text, in: area)
    }

    private func draw(_ text: NSAttributedString, in area: NSRect) {
        let height = ceil(text.size().height)
        text.draw(with: NSRect(x: area.minX, y: (area.height - height) / 2, width: area.width, height: height),
                  options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine])
    }
}
