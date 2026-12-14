import Foundation

/// Minimal ZIP writer for theme packages. It stores entries uncompressed on
/// purpose: packages contain a handful of already-compressed JPEGs and a small
/// JSON manifest, and a stored archive keeps the implementation auditable.
struct ZipWriter {
    struct Entry {
        let path: String
        let data: Data
        let modificationDate: Date
    }

    static func archive(entries: [Entry]) -> Data {
        var output = Data()
        var centralDirectory = Data()
        var offsets: [Int] = []

        for entry in entries {
            let nameData = Data(entry.path.utf8)
            let crc = crc32(entry.data)
            let (time, date) = dosDateTime(entry.modificationDate)
            let offset = output.count
            offsets.append(offset)

            output.append(uint32: 0x04034b50)
            output.append(uint16: 20)
            output.append(uint16: 0x0800) // UTF-8 names
            output.append(uint16: 0)      // stored
            output.append(uint16: time)
            output.append(uint16: date)
            output.append(uint32: crc)
            output.append(uint32: UInt32(entry.data.count))
            output.append(uint32: UInt32(entry.data.count))
            output.append(uint16: UInt16(nameData.count))
            output.append(uint16: 0)
            output.append(nameData)
            output.append(entry.data)
        }

        let centralStart = output.count
        for (index, entry) in entries.enumerated() {
            let nameData = Data(entry.path.utf8)
            let crc = crc32(entry.data)
            let (time, date) = dosDateTime(entry.modificationDate)

            centralDirectory.append(uint32: 0x02014b50)
            centralDirectory.append(uint16: 20)
            centralDirectory.append(uint16: 20)
            centralDirectory.append(uint16: 0x0800)
            centralDirectory.append(uint16: 0)
            centralDirectory.append(uint16: time)
            centralDirectory.append(uint16: date)
            centralDirectory.append(uint32: crc)
            centralDirectory.append(uint32: UInt32(entry.data.count))
            centralDirectory.append(uint32: UInt32(entry.data.count))
            centralDirectory.append(uint16: UInt16(nameData.count))
            centralDirectory.append(uint16: 0)
            centralDirectory.append(uint16: 0)
            centralDirectory.append(uint16: 0)
            centralDirectory.append(uint16: 0)
            centralDirectory.append(uint32: 0)
            centralDirectory.append(uint32: UInt32(offsets[index]))
            centralDirectory.append(nameData)
        }

        output.append(centralDirectory)
        output.append(uint32: 0x06054b50)
        output.append(uint16: 0)
        output.append(uint16: 0)
        output.append(uint16: UInt16(entries.count))
        output.append(uint16: UInt16(entries.count))
        output.append(uint32: UInt32(centralDirectory.count))
        output.append(uint32: UInt32(centralStart))
        output.append(uint16: 0)

        return output
    }

    // MARK: - Helpers

    private static let crcTable: [UInt32] = {
        (0..<256).map { index -> UInt32 in
            var value = UInt32(index)
            for _ in 0..<8 {
                value = (value & 1) == 1 ? (0xEDB88320 ^ (value >> 1)) : (value >> 1)
            }
            return value
        }
    }()

    static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            crc = crcTable[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    private static func dosDateTime(_ date: Date) -> (UInt16, UInt16) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        let year = max(1980, components.year ?? 1980)
        let month = components.month ?? 1
        let day = components.day ?? 1
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        let second = (components.second ?? 0) / 2

        let time = UInt16((hour << 11) | (minute << 5) | second)
        let dosDate = UInt16(((year - 1980) << 9) | (month << 5) | day)
        return (time, dosDate)
    }
}

private extension Data {
    mutating func append(uint16 value: UInt16) {
        append(UInt8(value & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
    }

    mutating func append(uint32 value: UInt32) {
        append(UInt8(value & 0xFF))
        append(UInt8((value >> 8) & 0xFF))
        append(UInt8((value >> 16) & 0xFF))
        append(UInt8((value >> 24) & 0xFF))
    }
}
