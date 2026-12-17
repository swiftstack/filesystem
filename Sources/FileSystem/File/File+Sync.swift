import Platform

extension File {
    public func sync() throws {
        guard let descriptor = descriptor else {
            throw Error.closed
        }
        try system { fsync(descriptor.rawValue) }
    }
}
