import Stream
import Platform

extension File: Seekable {
    public func seek(to offset: Int, from origin: SeekOrigin) throws {
        guard let descriptor = descriptor else {
            throw Error.closed
        }
        try system { lseek(descriptor.rawValue, offset, origin.rawValue) }
    }
}

extension SeekOrigin {
    var rawValue: Int32 {
        switch self {
        case .end: return SEEK_END
        case .current: return SEEK_CUR
        case .begin: return SEEK_SET
        }
    }
}
