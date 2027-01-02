import SwiftUI

struct MarkdownPreview: View {
    let markdown: String

    private enum BlockKind {
        case heading(Int, [ColorSegment])
        case paragraph([ColorSegment])
        case bullet([ColorSegment])
        case ordered(String, [ColorSegment])
        case quote([ColorSegment])
        case code(String)
        case rule
        case gap
        case task(Bool, [ColorSegment])
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 3) {
                ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                    blockView(block)
                }
                if blocks.isEmpty {
                    Text("Nada para previsualizar todavía.")
                        .font(.system(size: 13))
                        .foregroundStyle(.black.opacity(0.35))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .textSelection(.enabled)
        }
    }

    private var blocks: [BlockKind] {
        parseBlocks(markdown)
    }

    @ViewBuilder
    private func blockView(_ kind: BlockKind) -> some View {
        switch kind {
        case .heading(let level, let text):
            inlineText(text, baseSize: headingSize(level))
                .font(.system(size: headingSize(level), weight: level <= 2 ? .bold : .semibold))
                .padding(.top, 6)

        case .paragraph(let text):
            inlineText(text, baseSize: 13.5)
                .font(.system(size: 13.5))
                .lineSpacing(2.5)

        case .bullet(let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("•").foregroundStyle(.black.opacity(0.45))
                inlineText(text, baseSize: 13.5).font(.system(size: 13.5))
            }

        case .task(let checked, let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(checked ? "☑" : "☐")
                    .foregroundStyle(checked ? Color.accentColor : Color.black.opacity(0.55))
                inlineText(text, baseSize: 13.5).font(.system(size: 13.5))
            }

        case .ordered(let number, let text):
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(number).").foregroundStyle(.black.opacity(0.45))
                inlineText(text, baseSize: 13.5).font(.system(size: 13.5))
            }

        case .quote(let text):
            HStack(alignment: .top, spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(Color.black.opacity(0.18))
                    .frame(width: 3)
                inlineText(text, baseSize: 13.5)
                    .italic()
                    .font(.system(size: 13.5))
            }
            .fixedSize(horizontal: false, vertical: true)

        case .code(let text):
            Text(text)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(Color.black.opacity(0.58))
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.05), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                .textSelection(.enabled)

        case .rule:
            Rectangle()
                .fill(Color.black.opacity(0.12))
                .frame(height: 1)
                .padding(.vertical, 4)

        case .gap:
            Color.clear
                .frame(height: 12)
        }
    }

    private func headingSize(_ level: Int) -> CGFloat {
        switch level {
        case 1: return 22
        case 2: return 18
        case 3: return 15.5
        default: return 14
        }
    }

    private func inlineText(_ segments: [ColorSegment], baseSize: CGFloat) -> Text {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        let iconSize = max(12, baseSize * 1.15)
        var result = Text("")
        for piece in GraphicMarkdown.pieces(from: segments) {
            switch piece {
            case .text(let text, let hex):
                var attributed = (try? AttributedString(markdown: text, options: options))
                    ?? AttributedString(text)
                let codeRanges = attributed.runs.compactMap { run -> Range<AttributedString.Index>? in
                    guard let intent = run.inlinePresentationIntent, intent.contains(.code) else { return nil }
                    return run.range
                }
                for range in codeRanges {
                    attributed[range].foregroundColor = Color.black.opacity(0.58)
                }
                if let hex, let color = ColorMarkdown.color(fromHex: hex) {
                    attributed.foregroundColor = color
                }
                result = result + Text(attributed)
            case .icon(let name, let mono):
                if let image = GraphicMarkdown.iconImage(named: name, pointSize: iconSize, mono: mono) {
                    result = result + Text(Image(nsImage: image))
                } else {
                    result = result + Text("[icono: \(name)]")
                }
            case .graphic(let name):
                if let image = GraphicMarkdown.graphicImage(named: name, maxWidth: 420, maxHeight: 320) {
                    result = result + Text(Image(nsImage: image))
                } else {
                    result = result + Text("[gráfico: \(name)]")
                }
            }
        }
        return result
    }

    private func parseBlocks(_ source: String) -> [BlockKind] {
        var blocks: [BlockKind] = []
        let lines = source.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var paragraph: [ColorSegment] = []
        var colorStack: [String] = []
        var index = 0

        func flushParagraph() {
            guard !paragraph.isEmpty else { return }
            blocks.append(.paragraph(paragraph))
            paragraph.removeAll()
        }

        func appendParagraphLine(_ lineSegments: [ColorSegment]) {
            if !paragraph.isEmpty {
                ColorMarkdown.appendSegments([ColorSegment(text: "\n", hex: nil)], to: &paragraph)
            }
            ColorMarkdown.appendSegments(lineSegments, to: &paragraph)
        }

        while index < lines.count {
            let rawLine = lines[index]
            let rawTrimmed = rawLine.trimmingCharacters(in: .whitespaces)

            if rawTrimmed.hasPrefix("```") {
                flushParagraph()
                var codeLines: [String] = []
                index += 1
                while index < lines.count && !lines[index].trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                    codeLines.append(lines[index])
                    index += 1
                }
                index += 1
                blocks.append(.code(codeLines.joined(separator: "\n")))
                continue
            }

            var segments = ColorMarkdown.segments(fromLine: rawLine, stack: &colorStack)
            segments = ColorMarkdown.trimWhitespace(segments)
            let cleaned = ColorMarkdown.joinedText(segments)

            if cleaned.isEmpty {
                flushParagraph()
                if let last = blocks.last, !isGap(last) {
                    blocks.append(.gap)
                }
                index += 1
                continue
            }

            if let heading = parseHeading(cleaned) {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(heading.0 + 1, from: segments)
                blocks.append(.heading(heading.0, content))
                index += 1
                continue
            }

            if cleaned == "---" || cleaned == "***" || cleaned == "___" {
                flushParagraph()
                blocks.append(.rule)
                index += 1
                continue
            }

            if cleaned.hasPrefix("- ") || cleaned.hasPrefix("* ") || cleaned.hasPrefix("+ ") {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(2, from: segments)
                let contentText = ColorMarkdown.joinedText(content)
                if contentText.hasPrefix("[ ]") || contentText.hasPrefix("[x]") || contentText.hasPrefix("[X]") {
                    let checked = !contentText.hasPrefix("[ ]")
                    let rest = contentText.dropFirst(3)
                    let dropCount = 3 + (rest.hasPrefix(" ") ? 1 : 0)
                    let taskText = ColorMarkdown.dropFirstCharacters(dropCount, from: content)
                    blocks.append(.task(checked, taskText))
                } else {
                    blocks.append(.bullet(content))
                }
                index += 1
                continue
            }

            if cleaned.hasPrefix("> ") {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(2, from: segments)
                blocks.append(.quote(content))
                index += 1
                continue
            }

            if let ordered = parseOrdered(cleaned) {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(ordered.0.count + 2, from: segments)
                blocks.append(.ordered(ordered.0, content))
                index += 1
                continue
            }

            appendParagraphLine(segments)
            index += 1
        }

        flushParagraph()
        while let last = blocks.last, isGap(last) {
            blocks.removeLast()
        }
        return blocks
    }

    private func isGap(_ block: BlockKind) -> Bool {
        if case .gap = block { return true }
        return false
    }

    private func parseHeading(_ line: String) -> (Int, String)? {
        var count = 0
        for character in line {
            if character == "#" { count += 1 } else { break }
        }
        guard count >= 1, count <= 6 else { return nil }
        let rest = line.dropFirst(count)
        guard rest.hasPrefix(" ") else { return nil }
        return (count, rest.dropFirst().trimmingCharacters(in: .whitespaces))
    }

    private func parseOrdered(_ line: String) -> (String, String)? {
        let digits = line.prefix { $0.isNumber }
        guard !digits.isEmpty else { return nil }
        let rest = line.dropFirst(digits.count)
        guard rest.hasPrefix(". ") || rest.hasPrefix(") ") else { return nil }
        return (String(digits), String(rest.dropFirst(2)))
    }
}
