import Stream
import Platform

extension File: Seekable {
    public var position: Int {
        get throws {
            guard let descriptor = descriptor else {
                throw Error.closed
            }
            return Int(try system {
                lseek(descriptor.rawValue, 0, SEEK_CUR)
            })
        }
    }

    public func seek(to offset: Int, from origin: SeekOrigin) async throws {
        guard let descriptor = descriptor else {
            throw Error.closed
        }
        try system {
            lseek(descriptor.rawValue, offset, origin.rawValue)
        }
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
