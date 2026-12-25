import Foundation

/// Knows when Music starts mixing two songs. Music writes it in the system log:
///     ITEM TRANSITION SETUP      41476 => 41478      (long before)
///       | transition duration: 4.14
///     ITEM TRANSITION START      41476 => 41478      (the mix begins)
///     ITEM TRANSITION CANCELLED  41476 => 41478      (skipped or moved)
struct MixParser {
    enum Event: Equatable { case start(next: String, duration: Double), cancelled }

    private var lastSetup: String?
    private var durations: [String: Double] = [:]

    mutating func read(_ message: String) -> Event? {
        if let match = message.firstMatch(of: #/ITEM TRANSITION (SETUP|START|CANCELLED)\s+(\S+) => (\S+)/#) {
            let pair = "\(match.2) \(match.3)"
            switch match.1 {
            case "SETUP": lastSetup = pair
            case "START": return durations[pair].map { .start(next: String(match.3), duration: $0) }
            default: durations[pair] = nil; return .cancelled
            }
        } else if let match = message.firstMatch(of: #/transition duration: ([0-9.]+)/#), let pair = lastSetup, let duration = Double(match.1) {
            durations = [pair: duration]
        }
        return nil
    }
}

@MainActor final class MixWatcher {
    var onEvent: (MixParser.Event) -> Void = { _ in }
    private var log: Process?
    private var stopped = false

    func start() {
        // Music announces a mix as soon as a song starts: catch up on what it wrote before TouchTune was opened.
        let past = Pipe(), live = Pipe()
        let history = Self.log(["show", "--last", "15m"], to: past)
        let stream = Self.log(["stream", "--level", "default"], to: live)
        // `log` stops at once for accounts that may not read it: wait long before trying again.
        stream.terminationHandler = { [weak self] _ in
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(60))
                if let self, !self.stopped { self.start() }
            }
        }
        guard (try? stream.run()) != nil else { return }
        log = stream
        let hasHistory = (try? history.run()) != nil
        Task { [weak self] in
            var parser = MixParser()
            if hasHistory {
                for await line in past.lines { _ = Self.message(line).map { parser.read($0) } }
            }
            for await line in live.lines {
                if let event = Self.message(line).flatMap({ parser.read($0) }) { self?.onEvent(event) }
            }
        }
    }

    private static func log(_ arguments: [String], to pipe: Pipe) -> Process {
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/log")
        process.arguments = arguments + ["--style", "ndjson", "--predicate",
                                         #"process == "Music" AND category == "PlaybackEvents" AND (eventMessage CONTAINS "TRANSITION" OR eventMessage CONTAINS "transition duration")"#]
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice
        return process
    }

    private static func message(_ line: Data) -> String? {
        struct Line: Decodable { let eventMessage: String }
        return try? JSONDecoder().decode(Line.self, from: line).eventMessage
    }

    func stop() {
        stopped = true
        log?.terminate()
    }
}
