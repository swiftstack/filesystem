import Stream
import Platform

extension File {
    public typealias Stream = BufferedStream<File>

    public func open(
        flags: Flags = .read,
        permissions: Permissions = .file,
        bufferSize: Int = 4096
    ) throws -> Stream {
        do {
            try open(flags, permissions)
            return BufferedStream(baseStream: self, capacity: bufferSize)
        } catch let error as SystemError {
            throw File.Error(systemError: error)
        }
    }
}

extension File: Stream {
    public func read(
        to buffer: inout MutableSpan<UInt8>
    ) async throws -> Int {
        guard let descriptor = descriptor else {
            throw Error.closed
        }
        return try Platform.read(descriptor, to: &buffer)
    }

    public func write(
        _ buffer: Span<UInt8>
    ) async throws -> Int {
        guard let descriptor = descriptor else {
            throw Error.closed
        }
        return try Platform.write(descriptor, buffer)
    }
}
