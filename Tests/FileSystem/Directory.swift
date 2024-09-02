import Testing
import Platform
import FileSystem

@Suite(.serialized)
class DirectoryTests {
    let temp =  try! Path("/tmp/DirectoryTests")

    init() throws {
        try Directory.create(at: temp)
    }

    deinit {
        try? Directory.remove(at: temp)
    }

    @Test("Directory.Name")
    func directoryName() async throws {
        let name = try Directory.Name("test")
        #expect(name == "test")
    }

    @Test("directory.location")
    func directoryLocation() async throws {
        let directory = try Directory(name: "test", at: "/tmp")
        #expect(directory.location == "/tmp")
    }

    @Test("directory.path")
    func directoryPath() async throws {
        let directory = try Directory(at: "/tmp")
        #expect(directory.path == "/tmp")
    }

    @Test("directory.description")
    func directoryDescription() async throws {
        let directory = try Directory(name: "test", at: "/tmp")
        #expect(directory.description == "/tmp/test")
    }

    @Test("directory.isExists")
    func directoryExists() async throws {
        let directory = try Directory(at: temp.appending("testExists"))
        #expect(!directory.isExists)
    }

    @Test("directory.create()")
    func directoryCreate() async throws {
        let directory = try Directory(at: temp.appending("testCreate"))
        #expect(!directory.isExists)
        try directory.create()
        #expect(directory.isExists)
    }

    @Test("directory.create(withIntermediateDirectories:)")
    func directoryCreateIntermediate() async throws {
        let path = try temp.appending("testCreateIntermediate/one/two")
        let directory = try Directory(at: path)

        #expect(!directory.isExists)
        try directory.create(withIntermediateDirectories: true)
        #expect(directory.isExists)
    }

    @Test("directory.remove()")
    func directoryRemove() async throws {
        let directory = try Directory(at: temp.appending("testRemove"))
        try directory.create()
        try directory.remove()
        #expect(!directory.isExists)
    }

    @Test("directory.remove() including content")
    func directoryRemoveWithContent() async throws {
        let path = try temp.appending("testRemoveWithContent")
        try Directory.create(at: path.appending("one"))
        try Directory.remove(at: path)
        #expect(!Directory.isExists(at: path))
    }

    @Test("Directory.current")
    func directoryCurrent() async throws {
        let current = Directory.current?.name.description.lowercased()
        #expect(current == "filesystem" || current == "tmp")

        Directory.current = try Directory(at: temp)

        #if os(macOS)
        #expect(Directory.current == "/private/tmp/DirectoryTests")
        #else
        #expect(Directory.current == "/tmp/DirectoryTests")
        #endif
    }

    @Test("Directory.changeWorkingDirectory(to:)")
    func directoryChangeWorkingDirectory() async throws {
        let previous = Directory.current

        try Directory.changeWorkingDirectory(to: "/")
        #expect(Directory.current == "/")

        try Directory.changeWorkingDirectory(to: "/tmp")
        #if os(macOS)
        #expect(Directory.current == "/private/tmp")
        #else
        #expect(Directory.current == "/tmp")
        #endif

        Directory.current = previous
    }

    @Test("Directory(at:)")
    func directoryInitFromString() async throws {
        let path: String = "/"
        let directory = try Directory(at: path)
        #expect(directory.isExists)
    }

    @Test("directory.contents()")
    func directoryContents() async throws {
        let temp = try temp.appending("testContents")
        let dir1 = try Directory(name: "dir1", at: temp.string)
        try dir1.create()

        let directory = try Directory(at: temp)
        let contents = try directory.contents()

        #expect(contents == [.directory(dir1)])
    }

    @Test("Directory: Equatable")
    func directoryEquatable() async throws {
        let rootDirectoryString = "/"
        let tempDirectoryString = "/tmp"

        let rootDirectory = try Directory(at: rootDirectoryString)
        let tempDirectory = try Directory(at: tempDirectoryString)

        #expect(rootDirectory == rootDirectory)
        #expect(tempDirectory != rootDirectory)

        #expect(rootDirectory == rootDirectoryString)
        #expect(rootDirectoryString == rootDirectory)
    }

    @Test("Directory: StringProtocol")
    func directoryStringProtocol() async throws {
        _ = try Directory(at: "/tmp"[...])
        _ = try Directory(name: "tmp"[...], at: "/"[...])

        let directory = try Directory(at: "/")
        #expect(directory == String("/")[...])
        #expect(String("/")[...] == directory)
    }
}
