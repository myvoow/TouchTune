import Foundation
import Testing
@testable import TouchTune

/// The system log says nothing between two mixes: it must not hold up the current song.
@Test(.timeLimit(.minutes(1))) func silentPipeDoesNotBlockAnother() async throws {
    let silent = Pipe(), song = Pipe()
    let waiting = Task { for await _ in silent.lines {} }
    try await Task.sleep(for: .milliseconds(200))

    var lines = song.lines.makeAsyncIterator()
    song.fileHandleForWriting.write(Data("one\ntw".utf8))
    #expect(await lines.next() == Data("one".utf8))
    song.fileHandleForWriting.write(Data("o\n".utf8))
    #expect(await lines.next() == Data("two".utf8))

    try song.fileHandleForWriting.close()
    #expect(await lines.next() == nil)
    waiting.cancel()
}

/// Covers make lines much longer than what a pipe holds.
@Test(.timeLimit(.minutes(1))) func longLineArrivesWhole() async throws {
    let pipe = Pipe(), long = Data(repeating: 65, count: 500_000)
    var lines = pipe.lines.makeAsyncIterator()
    Thread.detachNewThread { pipe.fileHandleForWriting.write(long + Data("\n".utf8)) }
    #expect(await lines.next() == long)
}
