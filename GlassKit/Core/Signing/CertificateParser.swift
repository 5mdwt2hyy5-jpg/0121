import Foundation
import Security

struct CertificateSummary: Codable, Hashable, Identifiable, Sendable {
    let id: String
    let subject: String
    let notBefore: Date?
    let notAfter: Date?

    var isExpired: Bool {
        guard let notAfter else { return false }
        return notAfter < Date()
    }
}

enum DERError: Error {
    case truncated
    case invalidLength
    case tooDeep
}

/// Tiny ASN.1 DER reader. It only needs to walk a certificate far enough to
/// find the validity dates, so it deliberately supports just the subset used by
/// X.509 (definite lengths, constructed sequences).
struct DERNode {
    let tag: UInt8
    let content: Data
    let children: [DERNode]
}

enum DER {
    static func parse(_ data: Data) throws -> [DERNode] {
        var offset = 0
        return try parseNodes(data, offset: &offset, end: data.count, depth: 0)
    }

    private static func parseNodes(_ data: Data, offset: inout Int, end: Int, depth: Int) throws -> [DERNode] {
        guard depth < 32 else { throw DERError.tooDeep }

        var nodes: [DERNode] = []
        while offset < end {
            nodes.append(try parseNode(data, offset: &offset, end: end, depth: depth))
        }
        return nodes
    }

    private static func parseNode(_ data: Data, offset: inout Int, end: Int, depth: Int) throws -> DERNode {
        guard offset + 2 <= end else { throw DERError.truncated }

        let tag = data[offset]
        offset += 1

        let firstLength = Int(data[offset])
        offset += 1

        let length: Int
        if firstLength < 0x80 {
            length = firstLength
        } else {
            let byteCount = firstLength & 0x7F
            guard byteCount > 0, byteCount <= 4 else { throw DERError.invalidLength }
            guard offset + byteCount <= end else { throw DERError.truncated }

            var value = 0
            for _ in 0..<byteCount {
                value = (value << 8) | Int(data[offset])
                offset += 1
            }
            length = value
        }

        guard length >= 0, offset + length <= end else { throw DERError.truncated }

        let content = data.subdata(in: offset..<(offset + length))
        offset += length

        var children: [DERNode] = []
        if tag & 0x20 != 0 {
            var childOffset = 0
            children = try parseNodes(content, offset: &childOffset, end: content.count, depth: depth + 1)
        }

        return DERNode(tag: tag, content: content, children: children)
    }
}

enum CertificateParser {
    static func summary(der: Data, index: Int) -> CertificateSummary? {
        guard let certificate = SecCertificateCreateWithData(nil, der as CFData) else {
            return nil
        }

        let subject = (SecCertificateCopySubjectSummary(certificate) as String?) ?? "Certificate \(index + 1)"
        let validity = validityDates(der: der)

        return CertificateSummary(
            id: "cert-\(index)",
            subject: subject,
            notBefore: validity.notBefore,
            notAfter: validity.notAfter
        )
    }

    static func validityDates(der: Data) -> (notBefore: Date?, notAfter: Date?) {
        guard let root = try? DER.parse(der).first,
              root.tag == 0x30,
              let tbs = root.children.first,
              tbs.tag == 0x30 else {
            return (nil, nil)
        }

        // TBSCertificate starts with an optional [0] version field.
        let validityIndex = tbs.children.first?.tag == 0xA0 ? 4 : 3
        guard tbs.children.count > validityIndex,
              tbs.children[validityIndex].children.count >= 2 else {
            return (nil, nil)
        }

        let validity = tbs.children[validityIndex]
        let notBefore = parseTime(validity.children[0])
        let notAfter = parseTime(validity.children[1])
        return (notBefore, notAfter)
    }

    private static func parseTime(_ node: DERNode) -> Date? {
        guard node.tag == 0x17 || node.tag == 0x18 else { return nil }
        guard let string = String(data: node.content, encoding: .ascii) else { return nil }

        let digits = string.prefix { $0.isNumber }
        guard digits.count >= 10 else { return nil }

        let characters = Array(digits)
        func number(_ range: Range<Int>) -> Int? {
            Int(String(characters[range]))
        }

        let year: Int
        let monthIndex: Int
        if node.tag == 0x17 {
            guard let shortYear = number(0..<2) else { return nil }
            year = shortYear >= 50 ? 1900 + shortYear : 2000 + shortYear
            monthIndex = 2
        } else {
            guard let longYear = number(0..<4) else { return nil }
            year = longYear
            monthIndex = 4
        }

        guard let month = number(monthIndex..<(monthIndex + 2)),
              let day = number((monthIndex + 2)..<(monthIndex + 4)),
              let hour = number((monthIndex + 4)..<(monthIndex + 6)),
              let minute = number((monthIndex + 6)..<(monthIndex + 8)) else {
            return nil
        }

        var second = 0
        if characters.count >= monthIndex + 10, let value = number((monthIndex + 8)..<(monthIndex + 10)) {
            second = value
        }

        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        components.hour = hour
        components.minute = minute
        components.second = second

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        return calendar.date(from: components)
    }
}
