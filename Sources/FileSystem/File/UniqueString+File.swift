import UniqueString
import Stream

extension UniqueString {
    @inlinable
    public init(reading file: File) async throws {
        let stream = try file.open(flags: .read, permissions: .file)
        defer { try? file.close() }
        self = try await stream.readUntilEnd(as: UniqueString.self)
    }

    @inlinable
    public init<R: StreamReader>(
        reading reader: R
    ) async throws {
        self = try await reader.readUntilEnd(as: UniqueString.self)
    }
}
