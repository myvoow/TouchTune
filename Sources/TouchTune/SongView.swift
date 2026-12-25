import SwiftUI

/// The cover and the progress bar, and the animation that covers them during a mix.
@MainActor final class SongView: NSView {
    let cover = NSImageView()
    let progress = TrackView()
    private var overlay: NSView?

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        cover.imageScaling = .scaleProportionallyUpOrDown
        cover.wantsLayer = true
        cover.layer?.cornerRadius = 4
        cover.layer?.masksToBounds = true
        for view in [cover, progress] {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        setContentHuggingPriority(.init(1), for: .horizontal)
        NSLayoutConstraint.activate([
            // A minimum only: the Touch Bar stretches it, and drops the other items if it asks for too much.
            widthAnchor.constraint(greaterThanOrEqualToConstant: 240),
            heightAnchor.constraint(equalToConstant: 30),
            cover.leadingAnchor.constraint(equalTo: leadingAnchor),
            cover.topAnchor.constraint(equalTo: topAnchor),
            cover.widthAnchor.constraint(equalToConstant: 30),
            cover.heightAnchor.constraint(equalToConstant: 30),
            progress.leadingAnchor.constraint(equalTo: cover.trailingAnchor, constant: 8),
            progress.topAnchor.constraint(equalTo: topAnchor),
            progress.trailingAnchor.constraint(equalTo: trailingAnchor),
            progress.heightAnchor.constraint(equalToConstant: 30),
        ])
    }

    required init?(coder: NSCoder) { nil }

    func play(_ mix: Mix) {
        guard #available(macOS 26, *) else { return }
        overlay?.removeFromSuperview()
        let view = NSHostingView(rootView: MixView(mix: mix))
        view.frame = bounds
        view.autoresizingMask = [.width, .height]
        addSubview(view)
        overlay = view
        cover.isHidden = true
        progress.isHidden = true
    }

    func endMix() {
        overlay?.removeFromSuperview()
        overlay = nil
        cover.isHidden = false
        progress.isHidden = false
    }

    /// Softens the next change.
    func fade() {
        let fade = CATransition()
        fade.duration = 0.5
        layer?.add(fade, forKey: "fade")
    }
}
