import Logging
import Stream

public class FileLogHandler: LogHandler {
    public let label: String
    public var logLevel: Logger.Level = .info

    public var metadata = Logger.Metadata()

    public subscript(
        metadataKey metadataKey: String
    ) -> Logger.Metadata.Value? {
        get { metadata[metadataKey] }
        set { metadata[metadataKey] = newValue }
    }

    private let file: File
    private let stream: File.Stream

    convenience
    public init(label: String, fileAtPath path: String) throws {
        try self.init(label: label, fileAt: Path(path))
    }

    convenience
    public init(label: String, fileAt path: Path) throws {
        try self.init(label: label, file: .init(at: path))
    }

    public init(label: String, file: File) throws {
        self.label = label
        if !file.isExists {
            try file.create(withIntermediateDirectories: true)
        }
        let stream = try file.open(flags: [.write, .append])
        self.file = file
        self.stream = stream
    }

    public func log(
        level: Logger.Level,
        message: Logger.Message,
        metadata: Logger.Metadata?,
        source: String,
        file: String,
        function: String,
        line: UInt
    ) {
        guard level >= logLevel else { return }
        Task {
            let string = "\(label): [\(level)] \(message)"
            do {
                try await stream.write(string)
                try await stream.write("\n")
                try await stream.flush()
            } catch {
                print("can't write log message:", string)
            }
        }
    }
}
