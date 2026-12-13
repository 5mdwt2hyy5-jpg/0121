import Foundation

enum ZipError: Error, Equatable {
    case notAZipArchive
    case truncated
    case unsupportedCompression(Int)
    case unsupportedZip64
    case entryNotFound(String)
    case corruptEntry(String)
    case checksumMismatch(String)
}

/// Minimal read-only ZIP reader. iOS has no public ZIP API, so the container
/// is parsed directly (central directory, local headers, ZIP64 extra fields)
/// and entries are inflated with the bundled DEFLATE decoder. Only reading is
/// supported; GlassKit never rewrites an imported archive.
struct ZipArchive {
    struct Entry: Hashable {
        let path: String
        let method: UInt16
        let crc32: UInt32
        let compressedSize: Int
        let uncompressedSize: Int
        let localHeaderOffset: Int
    }

    let data: Data
    let entries: [Entry]

    init(data: Data) throws {
        self.data = data

        guard let eocd = Self.findEndOfCentralDirectory(in: data) else {
            throw ZipError.notAZipArchive
        }

        var entryCount = Int(Self.u16(data, eocd + 10))
        var directorySize = Int(Self.u32(data, eocd + 12))
        var directoryOffset = Int(Self.u32(data, eocd + 16))

        // ZIP64: the classic fields saturate and the real values live in the
        // ZIP64 end of central directory record.
        if entryCount == 0xFFFF || directorySize == 0xFFFFFFFF || directoryOffset == 0xFFFFFFFF {
            guard let zip64 = Self.findZip64EndOfCentralDirectory(in: data, eocd: eocd) else {
                throw ZipError.unsupportedZip64
            }
            entryCount = Int(Self.u64(data, zip64 + 32))
            directorySize = Int(Self.u64(data, zip64 + 40))
            directoryOffset = Int(Self.u64(data, zip64 + 48))
        }

        guard directoryOffset >= 0,
              directorySize >= 0,
              directoryOffset + directorySize <= data.count else {
            throw ZipError.truncated
        }

        var parsed: [Entry] = []
        parsed.reserveCapacity(entryCount)

        var cursor = directoryOffset
        for _ in 0..<entryCount {
            guard cursor + 46 <= data.count, Self.u32(data, cursor) == 0x02014b50 else {
                throw ZipError.truncated
            }

            let flags = Self.u16(data, cursor + 8)
            let method = Self.u16(data, cursor + 10)
            let crc = Self.u32(data, cursor + 16)
            var compressedSize = Int(Self.u32(data, cursor + 20))
            var uncompressedSize = Int(Self.u32(data, cursor + 24))
            let nameLength = Int(Self.u16(data, cursor + 28))
            let extraLength = Int(Self.u16(data, cursor + 30))
            let commentLength = Int(Self.u16(data, cursor + 32))
            var localOffset = Int(Self.u32(data, cursor + 42))

            guard cursor + 46 + nameLength + extraLength + commentLength <= data.count else {
                throw ZipError.truncated
            }

            let nameData = data.subdata(in: (cursor + 46)..<(cursor + 46 + nameLength))
            let name = String(data: nameData, encoding: .utf8) ?? String(decoding: nameData, as: UTF8.self)

            if compressedSize == 0xFFFFFFFF || uncompressedSize == 0xFFFFFFFF || localOffset == 0xFFFFFFFF {
                let extraStart = cursor + 46 + nameLength
                let extra = data.subdata(in: extraStart..<(extraStart + extraLength))
                if let zip64 = Self.readZip64Extra(extra) {
                    if uncompressedSize == 0xFFFFFFFF, let value = zip64.uncompressed { uncompressedSize = value }
                    if compressedSize == 0xFFFFFFFF, let value = zip64.compressed { compressedSize = value }
                    if localOffset == 0xFFFFFFFF, let value = zip64.offset { localOffset = value }
                }
            }

            // Bit 0 of the flags means the entry is encrypted.
            guard flags & 0x1 == 0 else { throw ZipError.corruptEntry(name) }

            parsed.append(Entry(
                path: name,
                method: method,
                crc32: crc,
                compressedSize: compressedSize,
                uncompressedSize: uncompressedSize,
                localHeaderOffset: localOffset
            ))

            cursor += 46 + nameLength + extraLength + commentLength
        }

        self.entries = parsed
    }

    func entry(path: String) -> Entry? {
        entries.first { $0.path == path }
    }

    func data(for entry: Entry, limit: Int? = nil) throws -> Data {
        let local = entry.localHeaderOffset
        guard local + 30 <= data.count, Self.u32(data, local) == 0x04034b50 else {
            throw ZipError.corruptEntry(entry.path)
        }

        let nameLength = Int(Self.u16(data, local + 26))
        let extraLength = Int(Self.u16(data, local + 28))
        let start = local + 30 + nameLength + extraLength
        let end = start + entry.compressedSize

        guard start >= 0, end <= data.count else { throw ZipError.truncated }

        let compressed = Array(data[start..<end])
        let output: [UInt8]

        switch entry.method {
        case 0:
            if let limit {
                output = Array(compressed.prefix(limit))
            } else {
                output = compressed
            }
        case 8:
            do {
                output = try Inflater.inflate(compressed, limit: limit)
            } catch {
                throw ZipError.corruptEntry(entry.path)
            }
        default:
            throw ZipError.unsupportedCompression(Int(entry.method))
        }

        // A limit intentionally produces a truncated entry; skip integrity
        // checks because they only apply to the complete file.
        if let limit, output.count >= limit {
            return Data(output)
        }

        guard entry.uncompressedSize == 0xFFFFFFFF || output.count == entry.uncompressedSize else {
            throw ZipError.corruptEntry(entry.path)
        }

        guard CRC32.checksum(output) == entry.crc32 else {
            throw ZipError.checksumMismatch(entry.path)
        }

        return Data(output)
    }

    // MARK: - Parsing helpers

    private static func findEndOfCentralDirectory(in data: Data) -> Int? {
        guard data.count >= 22 else { return nil }
        let lowerBound = max(0, data.count - 22 - 65535)
        var index = data.count - 22
        while index >= lowerBound {
            if u32(data, index) == 0x06054b50 {
                return index
            }
            index -= 1
        }
        return nil
    }

    private static func findZip64EndOfCentralDirectory(in data: Data, eocd: Int) -> Int? {
        guard eocd >= 20 else { return nil }
        let locator = eocd - 20
        guard u32(data, locator) == 0x07064b50 else { return nil }
        let offset = Int(u64(data, locator + 8))
        guard offset + 56 <= data.count, u32(data, offset) == 0x06064b50 else { return nil }
        return offset
    }

    private static func readZip64Extra(_ extra: Data) -> (uncompressed: Int?, compressed: Int?, offset: Int?)? {
        var cursor = 0
        while cursor + 4 <= extra.count {
            let identifier = UInt16(extra[cursor]) | (UInt16(extra[cursor + 1]) << 8)
            let size = Int(UInt16(extra[cursor + 2]) | (UInt16(extra[cursor + 3]) << 8))
            let bodyStart = cursor + 4
            guard bodyStart + size <= extra.count else { return nil }

            if identifier == 0x0001 {
                var body = bodyStart
                var uncompressed: Int?
                var compressed: Int?
                var offset: Int?

                if body + 8 <= bodyStart + size {
                    uncompressed = Int(Self.u64(extra, body)); body += 8
                }
                if body + 8 <= bodyStart + size {
                    compressed = Int(Self.u64(extra, body)); body += 8
                }
                if body + 8 <= bodyStart + size {
                    offset = Int(Self.u64(extra, body))
                }
                return (uncompressed, compressed, offset)
            }
            cursor = bodyStart + size
        }
        return nil
    }

    private static func u16(_ data: Data, _ offset: Int) -> UInt16 {
        guard offset >= 0, offset + 2 <= data.count else { return 0 }
        return UInt16(data[offset]) | (UInt16(data[offset + 1]) << 8)
    }

    private static func u32(_ data: Data, _ offset: Int) -> UInt32 {
        guard offset >= 0, offset + 4 <= data.count else { return 0 }
        return UInt32(data[offset])
            | (UInt32(data[offset + 1]) << 8)
            | (UInt32(data[offset + 2]) << 16)
            | (UInt32(data[offset + 3]) << 24)
    }

    private static func u64(_ data: Data, _ offset: Int) -> UInt64 {
        guard offset >= 0, offset + 8 <= data.count else { return 0 }
        var value: UInt64 = 0
        for index in 0..<8 {
            value |= UInt64(data[offset + index]) << (8 * UInt64(index))
        }
        return value
    }
}
