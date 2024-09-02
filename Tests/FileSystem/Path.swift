import Testing
import Platform
import FileSystem

@Test("path.components")
func pathComponents() async throws {
    let path = try Path("/")
    #expect(path == "/")
    #expect(path.components == [""])
}

@Test("path.description")
func pathDescription() async throws {
    let path = try Path("/tmp/test")
    #expect(path.description == "/tmp/test")
}

@Test("path.type == .absolute")
func pathAbsolute() async throws {
    let path = try Path("/tmp/test")
    #expect(path.components == ["", "tmp", "test"])
    #expect(path.type == .absolute)
}

@Test("path.type == .relative")
func pathRelative() async throws {
    let path = try Path("tmp/test")
    #expect(path.components == ["tmp", "test"])
    #expect(path.type == .relative)
}

@Test("path.string")
func pathString() async throws {
    let string = "/tmp/test"
    let path = try Path(string)
    #expect(path.components == ["", "tmp", "test"])
    #expect(path.string == string)
}

@Test("path.append(_)")
func pathAppend() async throws {
    var path = try Path("/tmp")
    try path.append("test")
    #expect(path.string == "/tmp/test")
}

@Test("path.appending(_)")
func pathAppending() async throws {
    let path = try Path("/tmp")
    let test = try path.appending("test")
    #expect(test.string == "/tmp/test")
}

@Test("path.appending(_/_)")
func pathAppendingMany() async throws {
    let path = try Path("/tmp")
    let test = try path.appending("one/two")
    #expect(test.string == "/tmp/one/two")
    #expect(test.components == ["", "tmp", "one", "two"])
}

@Test("path.append(Component(_))")
func pathAppendComponent() async throws {
    var path = try Path("/tmp")
    try path.append(Path.Component("test"))
    #expect(path.string == "/tmp/test")
}

@Test("path.appending(Component(_))")
func pathAppendingComponent() async throws {
    let path = try Path("/tmp")
    let combined = try path.appending(Path.Component("test"))
    #expect(combined.string == "/tmp/test")
}

@Test("path.append(Path(_))")
func pathAppendPath() async throws {
    var path = try Path("/tmp")
    try path.append(Path("test"))
    #expect(path.string == "/tmp/test")
}

@Test("path.appending(Path(_))")
func pathAppendingPath() async throws {
    let path = try Path("/tmp")
    let test = try Path("test")
    let combined = path.appending(test)
    #expect(combined.string == "/tmp/test")
}

@Test("path.deletingLastComponent")
func pathDeletingLastComponent() async throws {
    let path = try Path("/tmp/test")
    let tmp = path.deletingLastComponent
    #expect(tmp.string == "/tmp")
}

@Test("path.expandingTilde()")
func pathExpandTilde() async throws {
    // TODO: Fix the CI
    guard let home = Environment["HOME"],
        !home.isEmpty else {
            return
    }
    let path = try Path("~/test")
    let homeTest = try path.expandingTilde()

    var copy = path
    try copy.expandTilde()
    #expect(homeTest == copy)

    #if os(macOS)
    #expect(homeTest.string.starts(with: "/Users"))
    #else
    if !homeTest.string.starts(with: "/home") {
        #expect(homeTest.string.starts(with: "/root"))
    }
    #endif
    #expect(homeTest.string.suffix(5) == "/test")
}

@Test("Path: Equatable")
func pathEquatable() async throws {
    let pathString: String = "/"
    let path: Path = try .init(pathString)
    #expect(path == path)
    #expect(path == pathString)
    #expect(pathString == path)
}

@Test("Path: StringProtocol")
func pathStringProtocol() async throws {
    let pathSubstring: Substring = "/"[...]
    let pathComponentSubstring: Substring = "component"[...]

    var path = try Path(pathSubstring)
    #expect(path == pathSubstring)
    #expect(pathSubstring == path)

    try path.append(pathComponentSubstring)
    _ = try path.appending(pathComponentSubstring)
}
