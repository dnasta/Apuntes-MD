import Foundation

/// Conversor HTML -> Markdown basado en el árbol HTML que produce XMLDocument (libxml2 en modo HTML).
enum HTMLToMarkdown {
    static func convert(_ html: String) -> String? {
        guard !html.isEmpty else { return nil }
        let prepared = prepareHTML(html)
        guard let data = prepared.data(using: .utf8) else { return nil }
        guard let document = try? XMLDocument(data: data, options: [.documentTidyHTML]),
              let root = document.rootElement() else {
            return nil
        }
        let renderer = Renderer()
        let output = normalize(renderer.renderDocument(root))
        return output.isEmpty ? nil : output
    }

    /// Fuerza la codificación UTF-8 para que libxml2 no malinterprete los acentos.
    private static func prepareHTML(_ html: String) -> String {
        let meta = "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=utf-8\">"
        return meta + html
    }

    private static func normalize(_ text: String) -> String {
        var result = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .replacingOccurrences(of: "\u{00A0}", with: " ")

        result = result
            .components(separatedBy: "\n")
            .map { line -> String in
                var trimmed = line
                while trimmed.hasSuffix(" ") || trimmed.hasSuffix("\t") {
                    trimmed.removeLast()
                }
                return trimmed
            }
            .joined(separator: "\n")

        while result.contains("\n\n\n") {
            result = result.replacingOccurrences(of: "\n\n\n", with: "\n\n")
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private final class Renderer {
        private static let blockTags: Set<String> = [
            "html", "body", "p", "div", "section", "article", "header", "footer", "main", "aside", "nav",
            "h1", "h2", "h3", "h4", "h5", "h6", "ul", "ol", "li", "blockquote", "pre",
            "table", "hr", "dl", "dt", "dd", "figure", "figcaption", "center"
        ]

        private static let skipTags: Set<String> = [
            "script", "style", "head", "meta", "title", "link", "noscript", "xml"
        ]

        func renderDocument(_ root: XMLNode) -> String {
            var blocks: [String] = []
            collectBlocks(children: [root], into: &blocks)
            return blocks
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
                .joined(separator: "\n\n")
        }

        // MARK: - Bloques

        private func collectBlocks(children: [XMLNode], into blocks: inout [String]) {
            var pending = ""

            func flush() {
                let text = collapseSpaces(pending).trimmingCharacters(in: .whitespacesAndNewlines)
                pending = ""
                if !text.isEmpty {
                    blocks.append(text)
                }
            }

            for node in children {
                if node.kind == .text {
                    pending += cleanText(node.stringValue ?? "")
                    continue
                }
                if node.kind == .comment || node.kind == .processingInstruction {
                    continue
                }
                guard node.kind == .element, let name = tagName(node) else { continue }
                if Self.skipTags.contains(name) { continue }

                if !Self.blockTags.contains(name) && !hasBlockChild(node) {
                    pending += renderInline(node)
                    continue
                }

                flush()
                if let block = renderBlock(node, name: name), !block.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    blocks.append(block)
                }
            }
            flush()
        }

        private func renderBlock(_ node: XMLNode, name: String) -> String? {
            switch name {
            case "h1", "h2", "h3", "h4", "h5", "h6":
                let level = Int(name.dropFirst()) ?? 1
                let text = cleanParagraph(renderChildrenInline(node))
                guard !text.isEmpty else { return nil }
                return String(repeating: "#", count: level) + " " + text

            case "li":
                let text = cleanParagraph(renderChildrenInline(node))
                return text.isEmpty ? nil : "- " + text

            case "html", "body", "p", "div", "section", "article", "header", "footer", "main",
                 "aside", "nav", "center", "figure", "figcaption", "dt", "dd":
                if hasBlockChild(node) {
                    var inner: [String] = []
                    collectBlocks(children: node.children ?? [], into: &inner)
                    let joined = inner.filter { !$0.isEmpty }.joined(separator: "\n\n")
                    return joined.isEmpty ? nil : joined
                }
                let text = normalizeBullet(cleanParagraph(renderChildrenInline(node)))
                return text.isEmpty ? nil : text

            case "ul":
                let rendered = renderList(node, ordered: false, depth: 0)
                return rendered.isEmpty ? nil : rendered

            case "ol":
                let rendered = renderList(node, ordered: true, depth: 0)
                return rendered.isEmpty ? nil : rendered

            case "blockquote":
                var inner: [String] = []
                collectBlocks(children: node.children ?? [], into: &inner)
                let joined = inner.filter { !$0.isEmpty }.joined(separator: "\n\n")
                guard !joined.isEmpty else { return nil }
                return joined
                    .components(separatedBy: "\n")
                    .map { $0.isEmpty ? ">" : "> " + $0 }
                    .joined(separator: "\n")

            case "pre":
                let raw = rawText(node).trimmingCharacters(in: .newlines)
                guard !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
                return "```\n" + raw + "\n```"

            case "table":
                return renderTable(node)

            case "hr":
                return "---"

            case "dl":
                var inner: [String] = []
                collectBlocks(children: node.children ?? [], into: &inner)
                let joined = inner.filter { !$0.isEmpty }.joined(separator: "\n\n")
                return joined.isEmpty ? nil : joined

            default:
                if hasBlockChild(node) {
                    var inner: [String] = []
                    collectBlocks(children: node.children ?? [], into: &inner)
                    let joined = inner.filter { !$0.isEmpty }.joined(separator: "\n\n")
                    return joined.isEmpty ? nil : joined
                }
                return nil
            }
        }

        private func renderList(_ list: XMLNode, ordered: Bool, depth: Int) -> String {
            var lines: [String] = []
            var index = 0
            let indent = String(repeating: "  ", count: depth)

            for child in list.children ?? [] {
                guard child.kind == .element, let name = tagName(child) else { continue }

                if name == "ul" || name == "ol" {
                    let nested = renderList(child, ordered: name == "ol", depth: depth + 1)
                    if !nested.isEmpty { lines.append(nested) }
                    continue
                }

                guard name == "li" else {
                    let text = cleanParagraph(renderChildrenInline(child))
                    if !text.isEmpty { lines.append(indent + "- " + text) }
                    continue
                }

                index += 1
                var parts: [String] = []
                var nestedLines: [String] = []

                for liChild in child.children ?? [] {
                    if liChild.kind == .text {
                        parts.append(cleanText(liChild.stringValue ?? ""))
                        continue
                    }
                    guard liChild.kind == .element, let childName = tagName(liChild) else { continue }
                    if Self.skipTags.contains(childName) { continue }
                    if childName == "ul" || childName == "ol" {
                        let nested = renderList(liChild, ordered: childName == "ol", depth: depth + 1)
                        if !nested.isEmpty { nestedLines.append(nested) }
                    } else if childName == "p" || childName == "div" {
                        let text = cleanParagraph(renderChildrenInline(liChild))
                        if !text.isEmpty { parts.append(text) }
                    } else {
                        parts.append(renderInline(liChild))
                    }
                }

                let text = cleanParagraph(parts.joined(separator: " "))
                let marker = ordered ? "\(index). " : "- "
                var line = indent + marker + text
                if !nestedLines.isEmpty {
                    line += "\n" + nestedLines.joined(separator: "\n")
                }
                lines.append(line)
            }

            return lines.joined(separator: "\n")
        }

        private func renderTable(_ table: XMLNode) -> String? {
            var rows: [[String]] = []

            func collectRows(_ node: XMLNode) {
                for child in node.children ?? [] {
                    guard child.kind == .element, let name = tagName(child) else { continue }
                    if name == "tr" {
                        var cells: [String] = []
                        for cell in child.children ?? [] {
                            guard cell.kind == .element, let cellName = tagName(cell),
                                  cellName == "td" || cellName == "th" else { continue }
                            let text = cleanParagraph(renderChildrenInline(cell))
                                .replacingOccurrences(of: "|", with: "\\|")
                                .replacingOccurrences(of: "\n", with: "<br>")
                            cells.append(text)
                        }
                        if !cells.isEmpty { rows.append(cells) }
                    } else if name == "thead" || name == "tbody" || name == "tfoot" {
                        collectRows(child)
                    }
                }
            }
            collectRows(table)

            guard !rows.isEmpty else { return nil }
            let columnCount = rows.map(\.count).max() ?? 1
            guard columnCount > 1 else {
                return rows.flatMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n")
            }

            let padded = rows.map { row in
                row + Array(repeating: "", count: columnCount - row.count)
            }
            var lines = [
                "| " + padded[0].joined(separator: " | ") + " |",
                "| " + Array(repeating: "---", count: columnCount).joined(separator: " | ") + " |"
            ]
            for row in padded.dropFirst() {
                lines.append("| " + row.joined(separator: " | ") + " |")
            }
            return lines.joined(separator: "\n")
        }

        // MARK: - Inline

        private func renderChildrenInline(_ node: XMLNode) -> String {
            var result = ""
            for child in node.children ?? [] {
                if child.kind == .text {
                    result += cleanText(child.stringValue ?? "")
                } else if child.kind == .element {
                    result += renderInline(child)
                }
            }
            return result
        }

        private func renderInline(_ node: XMLNode) -> String {
            if node.kind == .text {
                return cleanText(node.stringValue ?? "")
            }
            guard node.kind == .element, let name = tagName(node) else { return "" }
            if Self.skipTags.contains(name) { return "" }

            switch name {
            case "br":
                return "\n"

            case "img":
                let alt = attr(node, "alt") ?? ""
                let src = attr(node, "src") ?? ""
                guard !src.isEmpty, !src.hasPrefix("data:") else { return alt }
                return "![\(alt)](\(src))"

            case "a":
                let inner = cleanParagraph(renderChildrenInline(node))
                let href = attr(node, "href") ?? ""
                guard !href.isEmpty, !inner.isEmpty else { return inner }
                return "[\(inner)](\(href))"

            case "b", "strong":
                return wrap(renderChildrenInline(node), with: "**")

            case "i", "em":
                return wrap(renderChildrenInline(node), with: "*")

            case "s", "strike", "del":
                return wrap(renderChildrenInline(node), with: "~~")

            case "code", "kbd", "samp", "tt":
                return wrapCode(renderChildrenInline(node))

            case "span", "font":
                var inner = renderChildrenInline(node)
                let style = (attr(node, "style") ?? "")
                    .lowercased()
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: "\"", with: "")
                if style.contains("font-weight:bold") || style.contains("font-weight:700") ||
                    style.contains("font-weight:600") || style.contains("font-weight:800") ||
                    style.contains("font-weight:900") {
                    inner = wrap(inner, with: "**")
                }
                if style.contains("font-style:italic") {
                    inner = wrap(inner, with: "*")
                }
                if style.contains("text-decoration:line-through") {
                    inner = wrap(inner, with: "~~")
                }
                if style.contains("font-family:courier") || style.contains("font-family:consolas") ||
                    style.contains("font-family:menlo") || style.contains("font-family:monospace") {
                    inner = wrapCode(inner)
                }
                return inner

            case "p", "div":
                let inner = renderChildrenInline(node)
                return inner.isEmpty ? "" : "\n" + inner + "\n"

            default:
                return renderChildrenInline(node)
            }
        }

        // MARK: - Utilidades

        private func tagName(_ node: XMLNode) -> String? {
            node.name?.lowercased()
        }

        private func attr(_ node: XMLNode, _ name: String) -> String? {
            (node as? XMLElement)?.attribute(forName: name)?.stringValue
        }

        private func hasBlockChild(_ node: XMLNode) -> Bool {
            for child in node.children ?? [] {
                if child.kind == .element, let name = tagName(child), Self.blockTags.contains(name) {
                    return true
                }
            }
            return false
        }

        private func rawText(_ node: XMLNode) -> String {
            var result = ""
            for child in node.children ?? [] {
                if child.kind == .text {
                    result += child.stringValue ?? ""
                } else if child.kind == .element {
                    let name = tagName(child) ?? ""
                    if name == "br" { result += "\n" } else { result += rawText(child) }
                }
            }
            return result
        }

        /// Colapsa todo whitespace (incluidos saltos de línea del HTML) a un espacio simple.
        private func cleanText(_ raw: String) -> String {
            let replaced = raw.replacingOccurrences(of: "\u{00A0}", with: " ")
            return replaced.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        }

        private func collapseSpaces(_ raw: String) -> String {
            var result = raw
            while result.contains("  ") {
                result = result.replacingOccurrences(of: "  ", with: " ")
            }
            return result
        }

        /// Word a veces pega las viñetas como carácter literal ("· texto"); las convertimos a "- ".
        private func normalizeBullet(_ text: String) -> String {
            let bullets: Set<Character> = ["·", "•", "▪", "◦", "‣", "∙", "●", "○", "■", "□"]
            guard let first = text.first, bullets.contains(first) else { return text }
            let rest = text.dropFirst()
            guard let second = rest.first, second == " " || second == "\t" else { return text }
            let content = rest.drop { $0 == " " || $0 == "\t" }
            return content.isEmpty ? text : "- " + content
        }

        private func cleanParagraph(_ raw: String) -> String {
            raw
                .components(separatedBy: "\n")
                .map { collapseSpaces($0).trimmingCharacters(in: .whitespaces) }
                .joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        private func wrap(_ raw: String, with marker: String) -> String {
            let leading = String(raw.prefix { $0 == " " || $0 == "\t" || $0 == "\n" })
            let withoutLeading = String(raw.dropFirst(leading.count))
            let trailing = String(withoutLeading.reversed().prefix { $0 == " " || $0 == "\t" || $0 == "\n" }.reversed())
            let core = String(withoutLeading.dropLast(trailing.count))
            guard !core.isEmpty else { return raw }
            return leading + marker + core + marker + trailing
        }

        private func wrapCode(_ raw: String) -> String {
            let leading = String(raw.prefix { $0 == " " || $0 == "\t" || $0 == "\n" })
            let withoutLeading = String(raw.dropFirst(leading.count))
            let trailing = String(withoutLeading.reversed().prefix { $0 == " " || $0 == "\t" || $0 == "\n" }.reversed())
            let core = String(withoutLeading.dropLast(trailing.count))
            guard !core.isEmpty else { return raw }
            let ticks = core.contains("`") ? "``" : "`"
            let pad = (core.hasPrefix("`") || core.hasSuffix("`")) ? " " : ""
            return leading + ticks + pad + core + pad + ticks + trailing
        }
    }
}
