import AppKit

/// Convierte texto con formato del portapapeles (HTML o RTF, por ejemplo de Word,
/// Pages o el navegador) a Markdown.
enum RichTextToMarkdown {
    static func fromPasteboard(_ pasteboard: NSPasteboard = .general) -> String? {
        let types = pasteboard.types ?? []
        let hasHTML = types.contains(.html)
        let hasRTF = types.contains(.rtf)

        guard hasHTML || hasRTF else { return nil }

        if hasHTML, let data = pasteboard.data(forType: .html),
           let html = decodeHTML(data),
           let markdown = HTMLToMarkdown.convert(html),
           !markdown.isEmpty {
            return markdown
        }

        if hasRTF, let data = pasteboard.data(forType: .rtf),
           let attributed = NSAttributedString(rtf: data, documentAttributes: nil) {
            let markdown = AttributedToMarkdown.convert(attributed)
            if !markdown.isEmpty {
                return markdown
            }
        }

        return nil
    }

    private static func decodeHTML(_ data: Data) -> String? {
        if let string = String(data: data, encoding: .utf8), string.contains("<") {
            return string
        }
        if let string = String(data: data, encoding: .utf16), string.contains("<") {
            return string
        }
        if let string = String(data: data, encoding: .isoLatin1), string.contains("<") {
            return string
        }
        return nil
    }
}
