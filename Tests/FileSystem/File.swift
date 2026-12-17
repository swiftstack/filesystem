import Testing
import Stream
import Platform
import UniqueString

@testable import FileSystem

@Test("File.Name")
func fileName() async throws {
    let name = try File.Name("file")
    #expect(name == "file")
    #expect(throws: File.Error.invalidName) {
        _ = try File.Name("")
    }
}

@Test("File(name:at:)")
func fileInit() async throws {
    try await withTempPath { temp in
        let path = try temp.appending("FileInit")
        let file = try File(name: "FileInit", at: temp)
        #expect(file.name == "FileInit")
        #expect(file.location == temp)
        #expect(file.path == path)
    }
}

@Test("File(at:Path)")
func fileInitPath() async throws {
    try await withTempPath { temp in
        let path = try temp.appending("FileInitPath")
        let file = try File(at: path)
        #expect(file.name == "FileInitPath")
        #expect(file.location == temp)
        #expect(file.path == path)
    }
}

@Test("File(at:String)")
func fileInitString() async throws {
    try await withTempPath { temp in
        let path = try temp.appending("FileInitString")
        let file = try File(at: path.string)
        #expect(file.name == "FileInitString")
        #expect(file.location == temp)
        #expect(file.path == path)
    }
}

@Test("file.description")
func fileDescription() async throws {
    try await withTempPath { temp in
        let file = try File(name: "FileDescription", at: temp)
        #expect(file.description == "file://\(temp)/FileDescription")
    }
}

@Test("file.open")
func fileOpen() async throws {
    try await withTempPath { temp in
        let file = try File(name: "FileOpen", at: temp)
        #expect(throws: File.Error.doesntExist) {
            _ = try file.open(flags: .read)
        }
        #expect(throws: File.Error.doesntExist) {
            _ = try file.open(flags: .write)
        }

        _ = try file.open(flags: .create)

        #expect(throws: File.Error.alreadyOpened) {
            _ = try file.open(flags: .read)
        }

        try file.close()

        _ = try file.open(flags: .write)
        try file.close()

        _ = try file.open(flags: [.read, .write])
        try file.close()

        try file.remove()
    }
}

@Test("file.isExists & file.create")
func fileExistsCreate() async throws {
    try await withTempPath { temp in
        let file = try File(name: "FileExistsCreate", at: temp)
        #expect(!file.isExists)
        try file.create()
        #expect(file.isExists)
    }
}

@Test("file.read & file.write")
func fileReadWrite() async throws {
    try await withTempPath { temp in
        await #expect(throws: Never.self) {
            let file = try File(name: "test.read-write", at: temp)
            let stream = try file.open(flags: [.write, .create, .truncate])
            try await stream.write("test string")
            try await stream.flush()
        }

        await #expect(throws: Never.self) {
            let file = try File(name: "test.read-write", at: temp)
            let string = try await UniqueString(reading: file)
            let equal = string == "test string"
            #expect(equal)
            try file.remove()
        }
    }
}

@Test("file.rename")
func fileRename() async throws {
    let originalName = try File.Name("test.file")
    let newName = try File.Name("new-test.file")

    try await withTempPath { temp in
        #expect(throws: Never.self) {
            let file = File(name: originalName, at: temp)
            try file.create()

            try file.rename(to: newName)
            #expect(!File.isExists(name: originalName, at: temp))
            #expect(File.isExists(name: newName, at: temp))
        }

        #expect(throws: Never.self) {
            try File.rename(newName, to: originalName, at: temp)
            #expect(File.isExists(name: originalName, at: temp))
            #expect(!File.isExists(name: newName, at: temp))
        }
    }
}

@Test("file lifetime")
func fileLifetime() async throws {
    var streamReader: (any StreamReader)?

    try await withTempPath { temp in
        let file = try File(name: "test.lifetime", at: temp)
        let stream = try file.open(flags: [.read, .write, .create])
        try await stream.write("test string")
        try await stream.flush()
        try await stream.seek(to: .begin)

        streamReader = stream
    }

    await #expect(throws: Never.self) {
        let reader = try #require(streamReader)
        let string = try await UniqueString(reading: reader)
        let equal = string == "test string"
        #expect(equal)
    }
}

@Test("file permissions")
func filePersmissions() async throws {
    let permissions = Permissions.file
    #expect(permissions.rawValue == 0x644)
    #expect(permissions.owner == [.read, .write])
    #expect(permissions.group == .read)
    #expect(permissions.others == .read)

    #expect(permissions.rawMask == S_IRUSR | S_IWUSR | S_IRGRP | S_IROTH)
}

@Test("File: Equatable")
func fileEquatable() async throws {
    #expect(try File(at: "/tmp/file") != (try File(at: "/file")))
    #expect(try File(at: "/file") == (try File(at: "/file")))
    #expect(try File(at: "/file") == String("/file"))

    let file = try File(at: "/file")
    #expect(file == String("/file"))
    #expect(String("/file") == file)
}

@Test("File: StringProtocol")
func fileStringProtocol() async throws {
    _ = try File(at: "/file"[...])
    _ = try File(name: "file"[...], at: "/"[...])
    _ = try File(name: "file"[...], at: Path("/"))

    let file = try File(at: "/file")
    #expect(file == String("/file")[...])
    #expect(String("/file")[...] == file)
}

@Test("file.size")
func fileSize() async throws {
    try await withTempPath { temp in
        let file = try File(name: "Size", at: temp)
        try file.create()
        #expect(file.size == 0)
        let stream = try file.open(flags: .write)
        try await stream.write(.a)
        try await stream.flush()
        #expect(file.size == 1)
    }
}
