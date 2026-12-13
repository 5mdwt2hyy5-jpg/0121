import Foundation

enum InflateError: Error, Equatable {
    case truncated
    case invalidBlockType
    case invalidCode
    case invalidDistance
    case outputTooLarge
    case invalidStoredLength
}

/// Raw DEFLATE (RFC 1951) decoder. ZIP entries are stored as raw deflate
/// streams without the zlib wrapper, which is why this exists instead of the
/// Compression framework.
struct Inflater {
    static let maximumOutputSize = 256 * 1024 * 1024

    private struct LimitReached: Error {}

    /// `limit` stops decoding once enough bytes were produced. It is used to
    /// read just the Mach-O headers of a very large executable without
    /// inflating hundreds of megabytes.
    static func inflate(_ input: [UInt8], limit: Int? = nil) throws -> [UInt8] {
        var reader = BitReader(bytes: input)
        var output: [UInt8] = []
        output.reserveCapacity(max(1024, min(input.count * 3, limit ?? maximumOutputSize)))

        var isFinal = false
        do {
            while !isFinal {
                isFinal = try reader.bit() == 1
                let blockType = try reader.bits(2)

                switch blockType {
                case 0:
                    try copyStoredBlock(&reader, into: &output, limit: limit)
                case 1:
                    try decodeHuffmanBlock(&reader,
                                           literal: Self.fixedLiteralTable,
                                           distance: Self.fixedDistanceTable,
                                           into: &output,
                                           limit: limit)
                case 2:
                    let tables = try readDynamicTables(&reader)
                    try decodeHuffmanBlock(&reader,
                                           literal: tables.literal,
                                           distance: tables.distance,
                                           into: &output,
                                           limit: limit)
                default:
                    throw InflateError.invalidBlockType
                }
            }
        } catch is LimitReached {
            // Partial output is expected when a limit is supplied.
        }
        return output
    }

    private static func enforceLimit(_ limit: Int?, _ output: inout [UInt8]) throws {
        guard let limit, output.count >= limit else { return }
        if output.count > limit {
            output.removeLast(output.count - limit)
        }
        throw LimitReached()
    }

    // MARK: - Blocks

    private static func copyStoredBlock(_ reader: inout BitReader, into output: inout [UInt8], limit: Int?) throws {
        reader.alignToByte()
        let length = Int(try reader.byte()) | (Int(try reader.byte()) << 8)
        let complement = Int(try reader.byte()) | (Int(try reader.byte()) << 8)
        guard (length ^ 0xFFFF) == complement else { throw InflateError.invalidStoredLength }

        var bytes = try reader.readBytes(length)
        if let limit {
            let remaining = max(0, limit - output.count)
            if bytes.count >= remaining {
                bytes = Array(bytes.prefix(remaining))
                output.append(contentsOf: bytes)
                throw LimitReached()
            }
        }

        guard output.count + bytes.count <= maximumOutputSize else { throw InflateError.outputTooLarge }
        output.append(contentsOf: bytes)
    }

    private static func decodeHuffmanBlock(
        _ reader: inout BitReader,
        literal: HuffmanTable,
        distance: HuffmanTable,
        into output: inout [UInt8],
        limit: Int?
    ) throws {
        while true {
            try enforceLimit(limit, &output)

            let symbol = try literal.decode(&reader)
            if symbol < 256 {
                guard output.count + 1 <= maximumOutputSize else { throw InflateError.outputTooLarge }
                output.append(UInt8(symbol))
                continue
            }
            if symbol == 256 { return }

            let lengthIndex = symbol - 257
            guard lengthIndex < lengthBase.count else { throw InflateError.invalidCode }

            let length = lengthBase[lengthIndex] + (try reader.bits(lengthExtra[lengthIndex]))

            let distanceSymbol = try distance.decode(&reader)
            guard distanceSymbol < distanceBase.count else { throw InflateError.invalidCode }
            let distanceValue = distanceBase[distanceSymbol] + (try reader.bits(distanceExtra[distanceSymbol]))

            guard distanceValue > 0, distanceValue <= output.count else { throw InflateError.invalidDistance }
            guard output.count + length <= maximumOutputSize else { throw InflateError.outputTooLarge }

            let start = output.count - distanceValue
            for index in 0..<length {
                output.append(output[start + index])
            }
            try enforceLimit(limit, &output)
        }
    }

    // MARK: - Dynamic tables

    private struct Tables {
        let literal: HuffmanTable
        let distance: HuffmanTable
    }

    private static func readDynamicTables(_ reader: inout BitReader) throws -> Tables {
        let literalCount = try reader.bits(5) + 257
        let distanceCount = try reader.bits(5) + 1
        let codeLengthCount = try reader.bits(4) + 4

        let order = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]
        var codeLengthLengths = [Int](repeating: 0, count: 19)
        for index in 0..<codeLengthCount {
            codeLengthLengths[order[index]] = try reader.bits(3)
        }
        let codeLengthTable = try HuffmanTable(lengths: codeLengthLengths)

        var lengths: [Int] = []
        lengths.reserveCapacity(literalCount + distanceCount)

        while lengths.count < literalCount + distanceCount {
            let symbol = try codeLengthTable.decode(&reader)
            switch symbol {
            case 0...15:
                lengths.append(symbol)
            case 16:
                guard let previous = lengths.last else { throw InflateError.invalidCode }
                let repeatCount = try reader.bits(2) + 3
                lengths.append(contentsOf: Array(repeating: previous, count: repeatCount))
            case 17:
                let repeatCount = try reader.bits(3) + 3
                lengths.append(contentsOf: Array(repeating: 0, count: repeatCount))
            case 18:
                let repeatCount = try reader.bits(7) + 11
                lengths.append(contentsOf: Array(repeating: 0, count: repeatCount))
            default:
                throw InflateError.invalidCode
            }
            guard lengths.count <= literalCount + distanceCount else { throw InflateError.invalidCode }
        }

        let literalLengths = Array(lengths[0..<literalCount])
        let distanceLengths = Array(lengths[literalCount..<(literalCount + distanceCount)])

        let literal = try HuffmanTable(lengths: literalLengths)
        // A distance alphabet with no codes is legal when no matches are used.
        let distance: HuffmanTable
        if distanceLengths.allSatisfy({ $0 == 0 }) {
            distance = try HuffmanTable(lengths: [1, 1])
        } else {
            distance = try HuffmanTable(lengths: distanceLengths)
        }

        return Tables(literal: literal, distance: distance)
    }

    // MARK: - Tables

    private static let lengthBase = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
                                     35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258]
    private static let lengthExtra = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
                                      3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0]
    private static let distanceBase = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
                                       257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145,
                                       8193, 12289, 16385, 24577]
    private static let distanceExtra = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
                                        7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13]

    private static let fixedLiteralTable: HuffmanTable = {
        var lengths = [Int](repeating: 8, count: 288)
        for symbol in 144...255 { lengths[symbol] = 9 }
        for symbol in 256...279 { lengths[symbol] = 7 }
        // 280...287 keep 8.
        return try! HuffmanTable(lengths: lengths)
    }()

    private static let fixedDistanceTable: HuffmanTable = {
        try! HuffmanTable(lengths: [Int](repeating: 5, count: 32))
    }()
}

// MARK: - Bit reader

struct BitReader {
    private let bytes: [UInt8]
    private var byteIndex = 0
    private var bitIndex = 0

    init(bytes: [UInt8]) {
        self.bytes = bytes
    }

    mutating func bit() throws -> Int {
        guard byteIndex < bytes.count else { throw InflateError.truncated }
        let value = (Int(bytes[byteIndex]) >> bitIndex) & 1
        bitIndex += 1
        if bitIndex == 8 {
            bitIndex = 0
            byteIndex += 1
        }
        return value
    }

    mutating func bits(_ count: Int) throws -> Int {
        var result = 0
        var shift = 0
        for _ in 0..<count {
            result |= try bit() << shift
            shift += 1
        }
        return result
    }

    mutating func byte() throws -> UInt8 {
        guard bitIndex == 0 else { throw InflateError.invalidCode }
        guard byteIndex < bytes.count else { throw InflateError.truncated }
        let value = bytes[byteIndex]
        byteIndex += 1
        return value
    }

    mutating func readBytes(_ count: Int) throws -> [UInt8] {
        guard bitIndex == 0 else { throw InflateError.invalidCode }
        guard byteIndex + count <= bytes.count else { throw InflateError.truncated }
        let slice = Array(bytes[byteIndex..<(byteIndex + count)])
        byteIndex += count
        return slice
    }

    mutating func alignToByte() {
        if bitIndex != 0 {
            bitIndex = 0
            byteIndex += 1
        }
    }
}

// MARK: - Huffman

struct HuffmanTable {
    private let counts: [Int]
    private let symbols: [Int]

    init(lengths: [Int]) throws {
        var counts = [Int](repeating: 0, count: 16)
        for length in lengths {
            guard length >= 0 && length <= 15 else { throw InflateError.invalidCode }
            if length > 0 { counts[length] += 1 }
        }

        var offsets = [Int](repeating: 0, count: 16)
        var total = 0
        for length in 1...15 {
            offsets[length] = total
            total += counts[length]
        }

        var symbols = [Int](repeating: 0, count: total)
        for (symbol, length) in lengths.enumerated() where length > 0 {
            symbols[offsets[length]] = symbol
            offsets[length] += 1
        }

        self.counts = counts
        self.symbols = symbols
    }

    func decode(_ reader: inout BitReader) throws -> Int {
        var code = 0
        var first = 0
        var index = 0

        for length in 1...15 {
            code |= try reader.bit()
            let count = counts[length]
            if code - first < count {
                return symbols[index + code - first]
            }
            index += count
            first = (first + count) << 1
            code <<= 1
        }
        throw InflateError.invalidCode
    }
}

// MARK: - CRC32

enum CRC32 {
    private static let table: [UInt32] = {
        (0..<256).map { value -> UInt32 in
            var crc = UInt32(value)
            for _ in 0..<8 {
                crc = (crc & 1) == 1 ? (0xEDB88320 ^ (crc >> 1)) : (crc >> 1)
            }
            return crc
        }
    }()

    static func checksum(_ bytes: [UInt8], seed: UInt32 = 0) -> UInt32 {
        var crc = seed ^ 0xFFFFFFFF
        for byte in bytes {
            crc = table[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }
}
