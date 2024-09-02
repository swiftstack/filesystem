import Testing
import FileSystem
@testable import Logging

// FIXME:

@Test("FileLogHandler")
func fileLogHandler() async throws {
    try await withTempPath { temp in
        #expect(throws: Never.self) {
            let file = try File(name: "logger", at: temp)
            #expect(!file.isExists)

            LoggingSystem.bootstrapInternal { label in
                try! FileLogHandler(label: label, file: file)
            }
            let logger = Logger(label: "test")
            logger.info("message")

            #expect(file.isExists)
        }

        await #expect(throws: Never.self) {
            let file = try File(name: "logger", at: temp)
            let stream = try file.open(flags: .read).inputStream
            let content = try await stream.readUntilEnd(as: String.self)
            #expect(content == "test: [info] message\n")
        }
    }
}
