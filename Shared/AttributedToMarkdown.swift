import AppKit

/// Respaldo para portapapeles que solo traen RTF (sin HTML).
/// Recorre párrafos y atributos (negrita, cursiva, tachado, enlaces, listas y tamaños de fuente).
enum AttributedToMarkdown {
    static func convert(_ attributed: NSAttributedString) -> String {
        let full = attributed.string as NSString
        let length = full.length
        guard length > 0 else { return "" }

        // Tamaño de fuente dominante (ponderado por cantidad de caracteres).
        var sizeWeights: [CGFloat: Int] = [:]
        attributed.enumerateAttribute(.font, in: NSRange(location: 0, length: length)) { value, range, _ in
            if let font = value as? NSFont {
                sizeWeights[font.pointSize, default: 0] += range.length
            }
        }
        let bodySize = sizeWeights.max { $0.value < $1.value }?.key ?? 13

        var outputLines: [String] = []
        var cursor = 0

        while cursor < length {
            let lineRange = full.lineRange(for: NSRange(location: cursor, length: 0))
            let rawLine = full.substring(with: lineRange)
            cursor = NSMaxRange(lineRange)

            let trimmedLine = rawLine.trimmingCharacters(in: .newlines)
            if trimmedLine.trimmingCharacters(in: .whitespaces).isEmpty {
                outputLines.append("")
                continue
            }

            let lineEnd = NSMaxRange(lineRange)
            var first = lineRange.location
            while first < lineEnd {
                let ch = full.character(at: first)
                if ch != 10 && ch != 13 && ch != 32 && ch != 9 { break }
                first += 1
            }
            guard first < lineEnd else { continue }

            var contentEnd = lineEnd
            while contentEnd > first {
                let ch = full.character(at: contentEnd - 1)
                if ch == 10 || ch == 13 { contentEnd -= 1 } else { break }
            }

            let paragraphStyle = attributed.attribute(.paragraphStyle, at: first, effectiveRange: nil) as? NSParagraphStyle
            let font = attributed.attribute(.font, at: first, effectiveRange: nil) as? NSFont

            var inline = ""
            if contentEnd > first {
                attributed.enumerateAttributes(in: NSRange(location: first, length: contentEnd - first)) { attrs, range, _ in
                    let fragment = full.substring(with: range)
                    inline += inlineFragment(fragment, attrs: attrs)
                }
            }
            inline = collapseSpaces(inline).trimmingCharacters(in: .whitespaces)

            // Listas
            if let textLists = paragraphStyle?.textLists, let list = textLists.first {
                let baseMarker = list.marker(forItemNumber: 1).trimmingCharacters(in: .whitespaces)
                let isOrdered = baseMarker.rangeOfCharacter(from: .decimalDigits) != nil
                let marker = isOrdered ? baseMarker + " " : "- "
                let depth = max(0, textLists.count - 1)
                let indent = String(repeating: "  ", count: depth)
                outputLines.append(indent + marker + inline)
                continue
            }

            // Encabezados por tamaño de fuente
            if let font = font {
                let bold = isBold(font)
                let size = font.pointSize
                var level = 0
                if size >= bodySize * 1.75 {
                    level = 1
                } else if size >= bodySize * 1.45 {
                    level = 2
                } else if size >= bodySize * 1.22 {
                    level = 3
                } else if size >= bodySize * 1.10 && bold {
                    level = 4
                }
                if level > 0 {
                    var heading = inline
                    if heading.hasPrefix("**"), heading.hasSuffix("**"), heading.count > 4 {
                        heading = String(heading.dropFirst(2).dropLast(2))
                    }
                    outputLines.append(String(repeating: "#", count: level) + " " + heading)
                    continue
                }
            }

            outputLines.append(inline)
        }

        var result = outputLines.joined(separator: "\n")
        while result.contains("\n\n\n") {
            result = result.replacingOccurrences(of: "\n\n\n", with: "\n\n")
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func inlineFragment(_ fragment: String, attrs: [NSAttributedString.Key: Any]) -> String {
        guard !fragment.isEmpty else { return "" }
        var text = fragment
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\t", with: " ")

        var isCode = false
        var bold = false
        var italic = false
        if let font = attrs[.font] as? NSFont {
            let traits = NSFontManager.shared.traits(of: font)
            bold = traits.contains(.boldFontMask)
            italic = traits.contains(.italicFontMask)
            isCode = font.fontDescriptor.symbolicTraits.contains(.monoSpace)
        }

        if isCode {
            if !text.trimmingCharacters(in: .whitespaces).isEmpty {
                text = "`" + text + "`"
            }
        } else {
            text = escapeMarkdown(text)
        }

        if bold { text = wrap(text, with: "**") }
        if italic { text = wrap(text, with: "*") }

        if let strike = attrs[.strikethroughStyle] as? Int, strike != 0 {
            text = wrap(text, with: "~~")
        }

        if let url = attrs[.link] as? URL {
            text = "[\(text)](\(url.absoluteString))"
        } else if let urlString = attrs[.link] as? String, !urlString.isEmpty {
            text = "[\(text)](\(urlString))"
        }

        return text
    }

    private static func isBold(_ font: NSFont) -> Bool {
        NSFontManager.shared.traits(of: font).contains(.boldFontMask)
    }

    private static func escapeMarkdown(_ text: String) -> String {
        var result = ""
        result.reserveCapacity(text.count)
        for ch in text {
            switch ch {
            case "\\", "*", "_", "`", "[", "]":
                result.append("\\")
                result.append(ch)
            default:
                result.append(ch)
            }
        }
        return result
    }

    private static func collapseSpaces(_ raw: String) -> String {
        var result = raw
        while result.contains("  ") {
            result = result.replacingOccurrences(of: "  ", with: " ")
        }
        return result
    }

    private static func wrap(_ raw: String, with marker: String) -> String {
        let leading = String(raw.prefix { $0 == " " || $0 == "\t" })
        let withoutLeading = String(raw.dropFirst(leading.count))
        let trailing = String(withoutLeading.reversed().prefix { $0 == " " || $0 == "\t" }.reversed())
        let core = String(withoutLeading.dropLast(trailing.count))
        guard !core.isEmpty else { return raw }
        return leading + marker + core + marker + trailing
    }
}
