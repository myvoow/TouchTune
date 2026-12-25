import Foundation

extension Pipe {
    /// The lines written to the pipe, as they arrive.
    ///
    /// Do not use `fileHandleForReading.bytes.lines` instead: all the `bytes` of an app wait on the same thread,
    /// so a pipe with nothing to say (the system log between two mixes) holds up the others (the current song).
    var lines: AsyncStream<Data> {
        AsyncStream { continuation in
            var rest = Data()
            fileHandleForReading.readabilityHandler = { handle in
                let chunk = handle.availableData
                guard !chunk.isEmpty else {
                    handle.readabilityHandler = nil
                    return continuation.finish()
                }
                var parts = chunk.split(separator: UInt8(ascii: "\n"), omittingEmptySubsequences: false)
                let last = parts.removeLast()
                for part in parts {
                    continuation.yield(rest + part)
                    rest = Data()
                }
                rest += last
            }
        }
    }
}
