import SwiftUI

/// One of the two songs of a mix.
struct MixSong {
    var title: String
    var artist: String?
    var duration: Double?
    var cover: NSImage
    var color: NSColor
}

/// What the animation reads at each frame.
@MainActor final class Mix {
    let from: MixSong, to: MixSong
    let outgoing: Track
    /// The new song, once the system has switched to it.
    var incoming: Track?
    var nextCover: Data?
    let start: Date
    /// Seconds the drop takes to cross the bar, then to melt into the cover.
    let crossing: Double
    static let landing = 1.2

    init(from: MixSong, to: MixSong, outgoing: Track, duration: Double, start: Date = .now) {
        (self.from, self.to, self.outgoing, self.start) = (from, to, outgoing, start)
        crossing = min(max(duration, 1.8), 45)
    }

    var end: Date { start + crossing + Self.landing }
}

/// While AutoMix blends two songs, a drop of Liquid Glass carries the next cover across the bar.
@available(macOS 26, *) struct MixView: View {
    let mix: Mix
    private let height = 30.0, gap = 38.0 // cover and the space after it

    var body: some View {
        TimelineView(.animation) { timeline in
            GeometryReader { geometry in
                scene(at: timeline.date, width: geometry.size.width - gap)
            }
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    private func scene(at now: Date, width: Double) -> some View {
        let elapsed = now.timeIntervalSince(mix.start)
        let birth = smooth(ramp(elapsed, 0.05, 0.55))
        let crossed = ramp(elapsed, 0.3, mix.crossing), travel = smooth(crossed)
        let land = ramp(elapsed, mix.crossing, mix.crossing + Mix.landing), bounce = spring(land * 1.6)
        let x = (gap + width - 16) * (1 - travel) + 15 * travel // center of the drop
        let size = max(birth, 0.2)
        // Where the old song stops: the end of the bar until the drop is there to hide the seam.
        let seam = width + (x - gap - width) * birth
        // The glass stretches with the speed, less so in long mixes.
        let stretch = 34 * sin(.pi * crossed) * min(1, 4 / mix.crossing + 0.35)

        return GlassEffectContainer(spacing: 14) {
            ZStack(alignment: .topLeading) {
                bar(now, width: width, seam: seam, tint: smooth(ramp(elapsed, 0, 1.2)), reveal: land)
                    .frame(width: width, height: height)
                    .clipShape(.rect(cornerRadius: 6))
                    .offset(x: gap)

                ZStack {
                    Image(nsImage: mix.from.cover).resizable().scaledToFit().opacity(1 - ramp(land, 0.05, 0.3))
                    Image(nsImage: mix.to.cover).resizable().scaledToFit().opacity(ramp(land, 0.05, 0.3))
                }
                .frame(width: 30, height: 30)
                .clipShape(.rect(cornerRadius: 4))
                .scaleEffect(x: land > 0 ? 1.22 - 0.22 * bounce : 1, y: land > 0 ? 0.8 + 0.2 * bounce : 1)

                if birth > 0.02, land < 0.12 {
                    HStack(spacing: 0) {
                        Image(nsImage: mix.to.cover).resizable().scaledToFit().frame(width: 22, height: 22).clipShape(.circle).padding(3)
                        Spacer(minLength: 0)
                    }
                    .frame(width: max((28 + stretch) * birth, 6), height: 28 * size)
                    .glassEffect(.clear, in: .capsule)
                    .offset(x: x - 14, y: 15 - 14 * size)
                    .opacity(1 - ramp(land, 0.02, 0.12))
                }
                if land > 0, land < 0.32 {
                    Color.clear.frame(width: 30, height: 30)
                        .glassEffect(.clear, in: .rect(cornerRadius: 6))
                        .scaleEffect(x: 1.3 - 0.3 * bounce, y: 0.82 + 0.18 * bounce)
                        .opacity(1 - ramp(land, 0.08, 0.32))
                }
            }
            .frame(width: gap + width, height: height, alignment: .topLeading)
        }
    }

    /// The old song on the left of the drop, the new one on its right.
    private func bar(_ now: Date, width: Double, seam: Double, tint: Double, reveal: Double) -> some View {
        let position = mix.incoming?.elapsed(at: now) ?? now.timeIntervalSince(mix.start)
        let fill = mix.to.duration.map { width * min(position / $0, 1) * smooth(ramp(reveal, 0.15, 0.85)) } ?? 0
        let oldPosition = mix.outgoing.elapsed(at: now)
        let oldFill = mix.from.duration.map { width * oldPosition / $0 } ?? 0
        let left = min(max(seam, 0), width)
        let old = Color(nsColor: mix.from.color), new = Color(nsColor: mix.to.color)

        return ZStack(alignment: .leading) {
            Color(white: 0.16)
            ZStack(alignment: .leading) {
                new.frame(width: fill)
                text(mix.to, position, .white, width).mask(alignment: .trailing) { Rectangle().frame(width: width - fill) }
                text(mix.to, position, mix.to.color.isLight ? .black : .white, width).mask(alignment: .leading) { Rectangle().frame(width: fill) }
            }
            .mask(alignment: .trailing) { Rectangle().frame(width: width - left) }

            if left > 0 {
                ZStack(alignment: .leading) {
                    // The next song's color spreads ahead of the drop.
                    LinearGradient(stops: [.init(color: old, location: max(0, (left - 40 - 130 * tint) / width)),
                                           .init(color: old.mix(with: new, by: tint), location: max(0.001, left / width))],
                                   startPoint: .leading, endPoint: .trailing)
                        .mask(alignment: .leading) { Rectangle().frame(width: oldFill) }
                    text(mix.from, oldPosition, .white, width).mask(alignment: .trailing) { Rectangle().frame(width: width - oldFill) }
                    text(mix.from, oldPosition, mix.from.color.isLight ? .black : .white, width).mask(alignment: .leading) { Rectangle().frame(width: oldFill) }
                }
                .mask(alignment: .leading) { Rectangle().frame(width: left) }
            }
        }
    }

    private func text(_ song: MixSong, _ position: Double, _ color: NSColor, _ width: Double) -> some View {
        SongText(label: SongLabel(title: song.title, artist: song.artist, position: position, duration: song.duration), color: color)
            .frame(width: width, height: height)
    }

    private func ramp(_ t: Double, _ a: Double, _ b: Double) -> Double { min(max((t - a) / (b - a), 0), 1) }
    private func smooth(_ x: Double) -> Double { x * x * x * (x * (x * 6 - 15) + 10) }
    private func spring(_ x: Double) -> Double { x <= 0 ? 0 : 1 - exp(-5.5 * x) * cos(11 * x) }
}

/// Drawn by the same code as the normal bar, so nothing moves when the animation begins or ends.
private struct SongText: View {
    let label: SongLabel
    let color: NSColor

    var body: some View {
        Canvas { context, size in
            context.withCGContext { cg in
                cg.setShouldSmoothFonts(false) // or it looks bolder than in the normal bar
                NSGraphicsContext.saveGraphicsState()
                NSGraphicsContext.current = NSGraphicsContext(cgContext: cg, flipped: true)
                label.draw(in: CGRect(origin: .zero, size: size), color: color)
                NSGraphicsContext.restoreGraphicsState()
            }
        }
    }
}
