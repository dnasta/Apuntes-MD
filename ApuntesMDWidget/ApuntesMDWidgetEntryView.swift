import WidgetKit
import SwiftUI

struct ApuntesMDWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: NoteEntry

    private var deepLink: URL {
        if let raw = entry.noteID, let uuid = UUID(uuidString: raw) {
            return SharedNoteStorage.deepLink(for: uuid)
        }
        return SharedNoteStorage.newNoteLink()
    }

    var body: some View {
        Group {
            if entry.isUnassigned {
                unassignedContent
            } else if entry.hasNote {
                noteContent
            } else {
                emptyContent
            }
        }
        .widgetURL(deepLink)
        .containerBackground(for: .widget) {
            WidgetGradientBackground()
        }
    }

    private var unassignedContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: "note.text")
                    .font(.system(size: 9.5, weight: .semibold))
                Text("Sin nota asignada")
                    .font(.system(size: 10.5, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.black.opacity(0.5))

            Spacer(minLength: 0)

            Image(systemName: "hand.tap")
                .font(.system(size: family == .systemSmall ? 15 : 18, weight: .medium))
                .foregroundStyle(.black.opacity(0.4))
            Text("Elegí esta nota")
                .font(.system(size: family == .systemSmall ? 12.5 : 14, weight: .semibold))
                .foregroundStyle(.black.opacity(0.82))
            Text("Clic derecho en el widget → Editar widget → Nota.")
                .font(.system(size: family == .systemSmall ? 10.5 : 12))
                .foregroundStyle(.black.opacity(0.55))
                .fixedSize(horizontal: false, vertical: true)
            Text("O hacé clic acá para crear una nota nueva.")
                .font(.system(size: family == .systemSmall ? 10.5 : 12))
                .foregroundStyle(.black.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, family == .systemSmall ? 13 : 16)
        .padding(.vertical, family == .systemSmall ? 12 : 14)
    }

    private var noteContent: some View {
        let horizontalPadding: CGFloat = family == .systemSmall ? 13 : 16
        let verticalPadding: CGFloat = family == .systemSmall ? 12 : 14
        let availableSize = entry.displaySize
        let innerWidth: CGFloat? = availableSize.width > 0 ? max(0, availableSize.width - horizontalPadding * 2) : nil
        let innerHeight: CGFloat? = availableSize.height > 0 ? max(0, availableSize.height - verticalPadding * 2) : nil

        return VStack(alignment: .leading, spacing: family == .systemSmall ? 5 : 7) {
            HStack(spacing: 5) {
                Image(systemName: "note.text")
                    .font(.system(size: 9.5, weight: .semibold))
                Text(entry.title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .foregroundStyle(.black.opacity(0.5))

            if entry.content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                VStack(alignment: .leading, spacing: 5) {
                    Image(systemName: "pencil.line")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(.black.opacity(0.42))
                    Text("Hacé clic para escribir…")
                        .font(.system(size: 12.5))
                        .foregroundStyle(.black.opacity(0.55))
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else {
                WidgetMarkdownView(markdown: entry.content, family: family)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                    .clipped()
            }
        }
        .frame(width: innerWidth, height: innerHeight, alignment: .topLeading)
        .clipped()
        .padding(.horizontal, horizontalPadding)
        .padding(.vertical, verticalPadding)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .clipped()
    }

    private var emptyContent: some View {
        VStack(spacing: 8) {
            Image(systemName: "note.text")
                .font(.system(size: 24, weight: .medium))
                .foregroundStyle(.black.opacity(0.45))
            Text("No hay notas")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.black.opacity(0.82))
            Text("Hacé clic para crear una")
                .font(.system(size: 11.5))
                .foregroundStyle(.black.opacity(0.5))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(14)
    }
}

struct WidgetGradientBackground: View {
    var body: some View {
        Color.white
    }
}

struct WidgetMarkdownView: View {
    let markdown: String
    let family: WidgetFamily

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

    private var isExtraLargePortrait: Bool {
        if #available(macOS 27.0, *) {
            return family == .systemExtraLargePortrait
        }
        return false
    }

    private var isThreeColumnFamily: Bool {
        family == .systemExtraLarge
    }

    private var scale: CGFloat {
        switch family {
        case .systemSmall:
            return 0.86
        case .systemExtraLarge:
            return 1.04
        default:
            return isExtraLargePortrait ? 1.04 : 1.0
        }
    }

    private var maxBlocks: Int {
        if isThreeColumnFamily || isExtraLargePortrait { return 60 }
        return 18
    }

    var body: some View {
        Group {
            if isThreeColumnFamily {
                let columns = splitIntoColumns(Array(blocks.prefix(maxBlocks)))
                HStack(alignment: .top, spacing: 12) {
                    ForEach(Array(columns.enumerated()), id: \.offset) { _, columnBlocks in
                        VStack(alignment: .leading, spacing: 2) {
                            ForEach(Array(columnBlocks.enumerated()), id: \.offset) { _, block in
                                blockView(block)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: family == .systemSmall ? 1.5 : 2) {
                    ForEach(Array(blocks.prefix(maxBlocks).enumerated()), id: \.offset) { _, block in
                        blockView(block)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func blockWeight(_ block: BlockKind) -> Double {
        switch block {
        case .heading(let level, let text):
            return Double(ColorMarkdown.joinedText(text).count + level * 4 + 8)
        case .paragraph(let text), .bullet(let text), .quote(let text), .task(_, let text):
            return Double(max(1, ColorMarkdown.joinedText(text).count) + 6)
        case .ordered(_, let text):
            return Double(max(1, ColorMarkdown.joinedText(text).count) + 6)
        case .code(let text):
            return Double(max(1, text.count) + 8)
        case .rule:
            return 4
        case .gap:
            return 2
        }
    }

    private func splitIntoColumns(_ blocks: [BlockKind]) -> [[BlockKind]] {
        guard !blocks.isEmpty else { return [[], [], []] }
        let weights = blocks.map(blockWeight)
        let total = weights.reduce(0, +)
        let target = total / 3

        var columns: [[BlockKind]] = [[]]
        var columnWeight: Double = 0

        for (index, block) in blocks.enumerated() {
            let remainingColumns = 3 - columns.count
            let remainingBlocks = blocks.count - index
            if columns.count < 3,
               !columns[columns.count - 1].isEmpty,
               columnWeight >= target,
               remainingBlocks >= remainingColumns {
                columns.append([])
                columnWeight = 0
            }
            columns[columns.count - 1].append(block)
            columnWeight += weights[index]
        }

        while columns.count < 3 {
            columns.append([])
        }
        return columns.map { column in
            var cleaned = column
            while let first = cleaned.first, isGap(first) { cleaned.removeFirst() }
            while let last = cleaned.last, isGap(last) { cleaned.removeLast() }
            return cleaned
        }
    }

    @ViewBuilder
    private func blockView(_ kind: BlockKind) -> some View {
        switch kind {
        case .heading(let level, let text):
            inlineText(text, baseSize: headingSize(level) * scale)
                .font(.system(size: headingSize(level) * scale, weight: level <= 2 ? .bold : .semibold))
                .foregroundStyle(Color.black.opacity(0.86))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

        case .paragraph(let text):
            inlineText(text, baseSize: 13 * scale)
                .font(.system(size: 13 * scale))
                .foregroundStyle(Color.black.opacity(0.80))
                .lineSpacing(1.5)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)

        case .bullet(let text):
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("•").foregroundStyle(Color.black.opacity(0.4))
                inlineText(text, baseSize: 13 * scale)
                    .foregroundStyle(Color.black.opacity(0.80))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.system(size: 13 * scale))
            .frame(maxWidth: .infinity, alignment: .leading)

        case .task(let checked, let text):
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(checked ? "☑" : "☐")
                    .foregroundStyle(checked ? Color.accentColor : Color.black.opacity(0.55))
                inlineText(text, baseSize: 13 * scale)
                    .foregroundStyle(Color.black.opacity(0.80))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.system(size: 13 * scale))
            .frame(maxWidth: .infinity, alignment: .leading)

        case .ordered(let number, let text):
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(number).").foregroundStyle(Color.black.opacity(0.4))
                inlineText(text, baseSize: 13 * scale)
                    .foregroundStyle(Color.black.opacity(0.80))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(.system(size: 13 * scale))
            .frame(maxWidth: .infinity, alignment: .leading)

        case .quote(let text):
            HStack(alignment: .top, spacing: 5) {
                RoundedRectangle(cornerRadius: 1)
                    .fill(Color.black.opacity(0.18))
                    .frame(width: 2)
                inlineText(text, baseSize: 13 * scale)
                    .italic()
                    .font(.system(size: 13 * scale))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

        case .code(let text):
            Text(text)
                .font(.system(size: 11.5 * scale, design: .monospaced))
                .foregroundStyle(Color.black.opacity(0.58))
                .padding(6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.05), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                .fixedSize(horizontal: false, vertical: true)
                .lineLimit(6)

        case .rule:
            Rectangle()
                .fill(Color.black.opacity(0.10))
                .frame(height: 1)
                .padding(.vertical, 2)

        case .gap:
            Color.clear
                .frame(height: family == .systemSmall ? 9 : 12)
        }
    }

    private func headingSize(_ level: Int) -> CGFloat {
        switch level {
        case 1: return 18
        case 2: return 15.5
        case 3: return 13.5
        default: return 12.5
        }
    }

    private func styleInlineCode(_ attributed: inout AttributedString) {
        let codeRanges = attributed.runs.compactMap { run -> Range<AttributedString.Index>? in
            guard let intent = run.inlinePresentationIntent, intent.contains(.code) else { return nil }
            return run.range
        }
        for range in codeRanges {
            attributed[range].foregroundColor = Color.black.opacity(0.58)
        }
    }

    private func inlineText(_ segments: [ColorSegment], baseSize: CGFloat) -> Text {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        let iconSize = max(11, baseSize * 1.15)
        let maxGraphicWidth: CGFloat
        let maxGraphicHeight: CGFloat
        if isThreeColumnFamily {
            maxGraphicWidth = 190
            maxGraphicHeight = 140
        } else if isExtraLargePortrait {
            maxGraphicWidth = 280
            maxGraphicHeight = 250
        } else if family == .systemSmall {
            maxGraphicWidth = 110
            maxGraphicHeight = 80
        } else {
            maxGraphicWidth = 270
            maxGraphicHeight = 165
        }
        var result = Text("")
        for piece in GraphicMarkdown.pieces(from: segments) {
            switch piece {
            case .text(let text, let hex):
                var attributed = (try? AttributedString(markdown: text, options: options))
                    ?? AttributedString(text)
                styleInlineCode(&attributed)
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
                if let image = GraphicMarkdown.graphicImage(named: name, maxWidth: maxGraphicWidth, maxHeight: maxGraphicHeight) {
                    result = result + Text(Image(nsImage: image))
                } else {
                    result = result + Text("[gráfico: \(name)]")
                }
            }
        }
        return result
    }

    private var blocks: [BlockKind] {
        parseBlocks(markdown)
    }

    private func parseBlocks(_ source: String) -> [BlockKind] {
        var result: [BlockKind] = []
        let lines = source.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var paragraph: [ColorSegment] = []
        var colorStack: [String] = []
        var index = 0

        func flushParagraph() {
            guard !paragraph.isEmpty else { return }
            result.append(.paragraph(paragraph))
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
                if !codeLines.isEmpty {
                    result.append(.code(codeLines.joined(separator: "\n")))
                }
                continue
            }

            var segments = ColorMarkdown.segments(fromLine: rawLine, stack: &colorStack)
            segments = ColorMarkdown.trimWhitespace(segments)
            let cleaned = ColorMarkdown.joinedText(segments)

            if cleaned.isEmpty {
                flushParagraph()
                if let last = result.last, !isGap(last) {
                    result.append(.gap)
                }
                index += 1
                continue
            }

            if let heading = parseHeading(cleaned) {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(heading.0 + 1, from: segments)
                result.append(.heading(heading.0, content))
                index += 1
                continue
            }

            if cleaned == "---" || cleaned == "***" || cleaned == "___" {
                flushParagraph()
                result.append(.rule)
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
                    result.append(.task(checked, taskText))
                } else {
                    result.append(.bullet(content))
                }
                index += 1
                continue
            }

            if cleaned.hasPrefix("> ") {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(2, from: segments)
                result.append(.quote(content))
                index += 1
                continue
            }

            if let ordered = parseOrdered(cleaned) {
                flushParagraph()
                let content = ColorMarkdown.dropFirstCharacters(ordered.0.count + 2, from: segments)
                result.append(.ordered(ordered.0, content))
                index += 1
                continue
            }

            appendParagraphLine(segments)
            index += 1
        }

        flushParagraph()
        while let last = result.last, isGap(last) {
            result.removeLast()
        }
        return result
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
