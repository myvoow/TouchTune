import Foundation

/// A song that is not playing yet, as NextSong prints it.
struct NextSong: Decodable {
    var title: String
    var artist: String?
    var duration: Double?
    var artworkData: Data?
}

/// Reads and controls Apple Music through mediaremote-adapter.
@MainActor final class Player {
    enum Command: String { case toggle = "2", next = "4", previous = "5" }

    var onChange: (Track?) -> Void = { _ in }
    private(set) var track: Track? { didSet { if track != oldValue { onChange(track) } } }
    private var stream: Process?
    private var stopped = false

    func start() {
        let process = adapter(["stream", "--no-diff", "--micros", "--debounce=200"])
        let pipe = Pipe()
        process.standardOutput = pipe
        process.terminationHandler = { [weak self] _ in Task { @MainActor in self?.restart() } }
        do { try process.run() } catch { return restart() }
        stream = process
        Task { [weak self] in
            for await line in pipe.lines {
                self?.track = Track.parse(line)
            }
        }
    }

    func stop() {
        stopped = true
        stream?.terminate()
    }

    static func demo(cover: String?) -> Track {
        Track(title: "Midnight City", artist: "M83", bundleIdentifier: "com.apple.Music", playing: true,
                      durationMicros: 243e6, elapsedTimeMicros: 92e6, timestampEpochMicros: Date.now.timeIntervalSince1970 * 1e6,
                      artworkData: cover.flatMap { try? Data(contentsOf: URL(filePath: $0)) })
    }

    // Commands go to whichever app is playing: only send them while that app is Music.
    func send(_ command: Command) {
        guard track != nil else { return }
        try? adapter(["send", command.rawValue]).run()
    }

    func seek(to seconds: Double) {
        guard track != nil else { return }
        track?.elapsedTimeMicros = seconds * 1e6
        track?.timestampEpochMicros = Date.now.timeIntervalSince1970 * 1e6
        try? adapter(["seek", String(Int(seconds * 1e6))]).run()
    }

    /// The song of the queue that has this number in Music's log.
    func song(number: String) async -> NextSong? {
        let resources = Bundle.main.resourceURL!
        let process = perl([resources.appending(path: "next-song.pl").path, resources.appending(path: "NextSong.dylib").path, number])
        let pipe = Pipe()
        process.standardOutput = pipe
        guard (try? process.run()) != nil else { return nil }
        let data = await Task.detached { try? pipe.fileHandleForReading.readToEnd() }.value
        return data.flatMap { try? JSONDecoder().decode(NextSong.self, from: $0) }
    }

    private func restart() {
        track = nil
        guard !stopped else { return }
        Task { try? await Task.sleep(for: .seconds(3)); if !stopped { start() } }
    }

    private func adapter(_ arguments: [String]) -> Process {
        let resources = Bundle.main.resourceURL!
        return perl([resources.appending(path: "mediaremote-adapter.pl").path,
                     resources.appending(path: "MediaRemoteAdapter.framework").path] + arguments)
    }

    private func perl(_ arguments: [String]) -> Process {
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/perl")
        process.arguments = arguments
        process.standardError = FileHandle.nullDevice
        process.standardOutput = FileHandle.nullDevice
        return process
    }
}
