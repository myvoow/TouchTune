import Foundation

/// One line of mediaremote-adapter's `stream` output.
struct Track: Decodable, Equatable {
    var title: String
    var artist: String?
    var bundleIdentifier: String
    var playing: Bool
    var playbackRate: Double?
    var durationMicros: Double?
    var elapsedTimeMicros: Double?
    var timestampEpochMicros: Double?
    var artworkData: Data?

    static func parse(_ line: Data) -> Track? {
        struct Line: Decodable { let payload: Track }
        guard let track = try? JSONDecoder().decode(Line.self, from: line).payload,
              track.bundleIdentifier == "com.apple.Music" else { return nil }
        return track
    }

    /// Seconds. Nil for live radio, which has no length.
    var duration: Double? {
        durationMicros.map { $0 / 1e6 }.flatMap { $0 > 0 && $0.isFinite ? $0 : nil }
    }

    /// The system only sends the position when something changes, so the time since then is added.
    func elapsed(at now: Date = .now) -> Double {
        var seconds = (elapsedTimeMicros ?? 0) / 1e6
        if playing, let stamp = timestampEpochMicros {
            seconds += max(0, now.timeIntervalSince1970 - stamp / 1e6) * (playbackRate.flatMap { $0 > 0 ? $0 : nil } ?? 1)
        }
        return min(max(0, seconds), duration ?? .greatestFiniteMagnitude)
    }

    static func clock(_ seconds: Double) -> String {
        let s = Int(seconds)
        return s >= 3600 ? String(format: "%d:%02d:%02d", s / 3600, s / 60 % 60, s % 60) : String(format: "%d:%02d", s / 60, s % 60)
    }
}
