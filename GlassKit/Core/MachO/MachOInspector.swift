import Foundation

struct MachOInfo: Equatable {
    var architectures: [String] = []
    var dylibs: [String] = []
    var rpaths: [String] = []
    var hasCodeSignature = false
    var isEncrypted = false

    mutating func merge(_ other: MachOInfo) {
        architectures.append(contentsOf: other.architectures)
        dylibs.append(contentsOf: other.dylibs)
        rpaths.append(contentsOf: other.rpaths)
        hasCodeSignature = hasCodeSignature || other.hasCodeSignature
        isEncrypted = isEncrypted || other.isEncrypted
    }
}

enum MachOError: Error {
    case unsupportedMagic
    case truncated
    case invalidLoadCommand
}

/// Reads the parts of a Mach-O file that matter for signing diagnostics:
/// architecture, loaded dynamic libraries, rpaths, signature load command and
/// encryption flag. Purely read-only; nothing is executed or modified.
enum MachOInspector {
    static func inspect(data: Data) throws -> MachOInfo {
        let bytes = [UInt8](data)
        guard bytes.count >= 28 else { throw MachOError.truncated }

        let littleMagic = readUInt32LE(bytes, 0)
        let bigMagic = readUInt32BE(bytes, 0)

        var info = MachOInfo()

        switch (littleMagic, bigMagic) {
        case (0xFEEDFACF, _):
            info.merge(try parseThin(bytes, offset: 0, is64: true))
        case (0xFEEDFACE, _):
            info.merge(try parseThin(bytes, offset: 0, is64: false))
        case (_, 0xCAFEBABE):
            info.merge(try parseFat(bytes, is64: false))
        case (_, 0xCAFEBABF):
            info.merge(try parseFat(bytes, is64: true))
        default:
            throw MachOError.unsupportedMagic
        }

        return info
    }

    // MARK: - Fat binary

    private static func parseFat(_ bytes: [UInt8], is64: Bool) throws -> MachOInfo {
        let count = Int(readUInt32BE(bytes, 4))
        guard count > 0, count < 64 else { throw MachOError.truncated }

        var info = MachOInfo()
        let stride = is64 ? 32 : 20

        for index in 0..<count {
            let entry = 8 + index * stride
            guard entry + stride <= bytes.count else { throw MachOError.truncated }

            let offset = is64
                ? Int(readUInt64BE(bytes, entry + 8))
                : Int(readUInt32BE(bytes, entry + 8))

            guard offset >= 0, offset + 28 <= bytes.count else { throw MachOError.truncated }
            info.merge(try parseThin(bytes, offset: offset, is64: true))
        }
        return info
    }

    // MARK: - Thin binary

    private static func parseThin(_ bytes: [UInt8], offset: Int, is64: Bool) throws -> MachOInfo {
        let headerSize = is64 ? 32 : 28
        guard offset + headerSize <= bytes.count else { throw MachOError.truncated }

        let cpuType = readUInt32LE(bytes, offset + 4)
        let commandCount = Int(readUInt32LE(bytes, offset + 16))
        let commandsSize = Int(readUInt32LE(bytes, offset + 20))

        guard commandCount < 4096, commandsSize >= 0 else { throw MachOError.invalidLoadCommand }
        guard offset + headerSize + commandsSize <= bytes.count else { throw MachOError.truncated }

        var info = MachOInfo()
        info.architectures = [architectureName(cpuType)]

        var cursor = offset + headerSize
        let end = cursor + commandsSize

        for _ in 0..<commandCount {
            guard cursor + 8 <= end else { throw MachOError.truncated }

            let command = readUInt32LE(bytes, cursor)
            let size = Int(readUInt32LE(bytes, cursor + 4))
            guard size >= 8, cursor + size <= end else { throw MachOError.invalidLoadCommand }

            switch command {
            case 0x0C, 0x8000_0018, 0x8000_001F:
                if let name = readLoadCommandString(bytes, commandStart: cursor, commandSize: size, stringOffset: 8) {
                    info.dylibs.append(name)
                }
            case 0x8000_001C:
                if let path = readLoadCommandString(bytes, commandStart: cursor, commandSize: size, stringOffset: 8) {
                    info.rpaths.append(path)
                }
            case 0x1D:
                info.hasCodeSignature = true
            case 0x21, 0x2C:
                if cursor + 20 <= bytes.count {
                    let cryptID = readUInt32LE(bytes, cursor + 16)
                    if cryptID != 0 { info.isEncrypted = true }
                }
            default:
                break
            }

            cursor += size
        }

        return info
    }

    private static func readLoadCommandString(
        _ bytes: [UInt8],
        commandStart: Int,
        commandSize: Int,
        stringOffset: Int
    ) -> String? {
        guard commandStart + stringOffset + 4 <= bytes.count else { return nil }
        let relative = Int(readUInt32LE(bytes, commandStart + stringOffset))
        guard relative > 0, relative < commandSize else { return nil }

        let start = commandStart + relative
        let limit = commandStart + commandSize
        guard start < limit, start < bytes.count else { return nil }

        var characters: [UInt8] = []
        var index = start
        while index < limit && index < bytes.count && bytes[index] != 0 {
            characters.append(bytes[index])
            index += 1
        }
        let name = String(decoding: characters, as: UTF8.self)
        return name.isEmpty ? nil : name
    }

    private static func architectureName(_ cpuType: UInt32) -> String {
        switch cpuType {
        case 0x0100_000C: "arm64"
        case 0x0200_000C: "arm64e"
        case 0x0000_000C: "armv7"
        case 0x0100_0007: "x86_64"
        case 0x0000_0007: "i386"
        default: String(format: "cpu_0x%08X", cpuType)
        }
    }

    // MARK: - Byte helpers

    private static func readUInt32LE(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
    }

    private static func readUInt32BE(_ bytes: [UInt8], _ offset: Int) -> UInt32 {
        (UInt32(bytes[offset]) << 24)
            | (UInt32(bytes[offset + 1]) << 16)
            | (UInt32(bytes[offset + 2]) << 8)
            | UInt32(bytes[offset + 3])
    }

    private static func readUInt64BE(_ bytes: [UInt8], _ offset: Int) -> UInt64 {
        var value: UInt64 = 0
        for index in 0..<8 {
            value = (value << 8) | UInt64(bytes[offset + index])
        }
        return value
    }
}
