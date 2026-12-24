import Foundation
import SwiftUI

struct ColorSegment: Equatable {
    var text: String
    var hex: String?
}

/// Soporte para el colorizador extendido `<!--color:#e11-->…<!--/color-->`.
/// Los renderizadores estándar de Markdown ignoran los comentarios HTML; ApuntesMD
/// los interpreta en la vista previa y en el widget, y los quita al exportar como
/// Markdown clásico.
enum ColorMarkdown {
    private static let directiveRegex = try! NSRegularExpression(
        pattern: "<!--\\s*(?:color\\s*:\\s*(#(?:[0-9A-Fa-f]{3}|[0-9A-Fa-f]{4}|[0-9A-Fa-f]{6}|[0-9A-Fa-f]{8}))|/color)\\s*-->",
        options: [.caseInsensitive]
    )

    /// Normaliza un color hexadecimal a `#rrggbb`/`#rrggbbaa` (en minúsculas).
    /// Acepta `#` opcional y 3, 4, 6 u 8 dígitos hexadecimales.
    static func normalizedHex(_ raw: String) -> String? {
        var value = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if value.hasPrefix("#") { value.removeFirst() }
        guard [3, 4, 6, 8].contains(value.count),
              value.allSatisfy({ $0.isHexDigit }) else {
            return nil
        }
        return "#" + value
    }

    static func color(fromHex raw: String) -> Color? {
        guard let normalized = normalizedHex(raw) else { return nil }
        var hex = String(normalized.dropFirst())
        if hex.count == 3 || hex.count == 4 {
            hex = hex.map { String(repeating: String($0), count: 2) }.joined()
        }
        guard hex.count == 6 || hex.count == 8,
              let value = UInt64(hex, radix: 16) else {
            return nil
        }
        let red, green, blue, alpha: Double
        if hex.count == 8 {
            red = Double((value >> 24) & 0xFF) / 255
            green = Double((value >> 16) & 0xFF) / 255
            blue = Double((value >> 8) & 0xFF) / 255
            alpha = Double(value & 0xFF) / 255
        } else {
            red = Double((value >> 16) & 0xFF) / 255
            green = Double((value >> 8) & 0xFF) / 255
            blue = Double(value & 0xFF) / 255
            alpha = 1
        }
        return Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }

    /// Analiza una línea, quita las directivas de color y devuelve el texto dividido
    /// en segmentos con el color activo. `stack` se conserva entre líneas para que un
    /// color abierto en una línea y cerrado en otra siga aplicándose.
    static func segments(fromLine line: String, stack: inout [String]) -> [ColorSegment] {
        let nsLine = line as NSString
        let fullRange = NSRange(location: 0, length: nsLine.length)
        let matches = directiveRegex.matches(in: line, options: [], range: fullRange)

        var result: [ColorSegment] = []
        var cursor = 0

        func append(_ text: String, hex: String?) {
            guard !text.isEmpty else { return }
            if let last = result.last, last.hex == hex {
                result[result.count - 1].text += text
            } else {
                result.append(ColorSegment(text: text, hex: hex))
            }
        }

        for match in matches {
            if match.range.location > cursor {
                let substring = nsLine.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
                append(substring, hex: stack.last)
            }

            let colorRange = match.range(at: 1)
            if colorRange.location != NSNotFound, let range = Range(colorRange, in: line) {
                if let normalized = normalizedHex(String(line[range])) {
                    stack.append(normalized)
                }
            } else {
                if !stack.isEmpty { stack.removeLast() }
            }

            cursor = NSMaxRange(match.range)
        }

        if cursor < nsLine.length {
            append(nsLine.substring(from: cursor), hex: stack.last)
        }
        return result
    }

    static func joinedText(_ segments: [ColorSegment]) -> String {
        segments.map(\.text).joined()
    }

    static func trimWhitespace(_ segments: [ColorSegment]) -> [ColorSegment] {
        var result = segments

        while let first = result.first {
            let text = String(first.text.drop { $0 == " " || $0 == "\t" })
            if text.isEmpty {
                result.removeFirst()
            } else {
                result[0].text = text
                break
            }
        }

        while let last = result.last {
            let text = String(last.text.reversed().drop { $0 == " " || $0 == "\t" }.reversed())
            if text.isEmpty {
                result.removeLast()
            } else {
                result[result.count - 1].text = text
                break
            }
        }

        return result
    }

    static func dropFirstCharacters(_ count: Int, from segments: [ColorSegment]) -> [ColorSegment] {
        var remaining = count
        var result = segments
        while remaining > 0, !result.isEmpty {
            let first = result[0]
            if first.text.count <= remaining {
                remaining -= first.text.count
                result.removeFirst()
            } else {
                result[0].text = String(first.text.dropFirst(remaining))
                remaining = 0
            }
        }
        return result
    }

    static func appendSegments(_ piece: [ColorSegment], to base: inout [ColorSegment]) {
        for segment in piece where !segment.text.isEmpty {
            if let last = base.last, last.hex == segment.hex {
                base[base.count - 1].text += segment.text
            } else {
                base.append(segment)
            }
        }
    }

    static func removingDirectives(from source: String) -> String {
        let range = NSRange(location: 0, length: (source as NSString).length)
        return directiveRegex.stringByReplacingMatches(in: source, options: [], range: range, withTemplate: "")
    }
}
