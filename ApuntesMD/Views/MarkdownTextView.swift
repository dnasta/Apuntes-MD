import AppKit
import SwiftUI

final class MarkdownEditorBridge: ObservableObject {
    @Published var selectedRange: NSRange = NSRange(location: 0, length: 0)
    weak var textView: NSTextView?

    func updateSelection(from textView: NSTextView) {
        let range = textView.selectedRange()
        if selectedRange != range {
            selectedRange = range
        }
    }

    func wrapSelection(prefix: String, suffix: String) {
        guard let textView else { return }
        let range = textView.selectedRange()
        guard range.length > 0 else { return }
        let source = textView.string as NSString
        guard NSMaxRange(range) <= source.length else { return }

        let selected = source.substring(with: range)
        let replacement = prefix + selected + suffix
        guard textView.shouldChangeText(in: range, replacementString: replacement) else { return }
        textView.replaceCharacters(in: range, with: replacement)
        textView.didChangeText()

        let innerRange = NSRange(
            location: range.location + (prefix as NSString).length,
            length: (selected as NSString).length
        )
        textView.setSelectedRange(innerRange)
        textView.window?.makeFirstResponder(textView)
        updateSelection(from: textView)
    }

    func insertAtCursor(_ text: String) {
        guard let textView else { return }
        let range = textView.selectedRange()
        guard textView.shouldChangeText(in: range, replacementString: text) else { return }
        textView.replaceCharacters(in: range, with: text)
        textView.didChangeText()
        let cursor = NSRange(location: range.location + (text as NSString).length, length: 0)
        textView.setSelectedRange(cursor)
        textView.window?.makeFirstResponder(textView)
        updateSelection(from: textView)
    }

    private static let colorOpenPattern = try! NSRegularExpression(
        pattern: "<!--\\s*color\\s*:\\s*#[0-9A-Fa-f]{3,8}\\s*-->",
        options: [.caseInsensitive]
    )
    private static let colorClosePattern = try! NSRegularExpression(
        pattern: "<!--\\s*/color\\s*-->",
        options: [.caseInsensitive]
    )

    /// Aplica el colorizador extendido reemplazando el color anterior si el texto
    /// seleccionado ya estaba coloreado, en lugar de anidar nuevas marcas.
    func applyColor(_ rawHex: String) {
        guard let textView, let hex = ColorMarkdown.normalizedHex(rawHex) else { return }
        let range = textView.selectedRange()
        guard range.length > 0 else { return }
        let source = textView.string as NSString
        guard NSMaxRange(range) <= source.length else { return }

        let newOpen = "<!--color:\(hex)-->"
        let closeTag = "<!--/color-->"
        let selected = source.substring(with: range)

        // Caso A: la selección incluye toda la envoltura <!--color:...-->…<!--/color-->
        if let match = Self.colorOpenPattern.firstMatch(in: selected, options: [], range: NSRange(location: 0, length: (selected as NSString).length)),
           match.range.location == 0,
           let closeMatch = Self.colorClosePattern.matches(in: selected, options: [], range: NSRange(location: 0, length: (selected as NSString).length)).last,
           NSMaxRange(closeMatch.range) == (selected as NSString).length {
            let inner = (selected as NSString).substring(with: NSRange(location: NSMaxRange(match.range), length: closeMatch.range.location - NSMaxRange(match.range)))
            let replacement = newOpen + inner + closeTag
            replace(range: range, with: replacement, selectingInnerLength: (inner as NSString).length, prefixLength: (newOpen as NSString).length)
            return
        }

        // Caso B: la selección es el contenido exacto de un color (marcas inmediatamente antes y después).
        let prefix = source.substring(to: range.location) as NSString
        let suffix = source.substring(from: NSMaxRange(range)) as NSString
        let prefixRange = NSRange(location: 0, length: prefix.length)
        let suffixRange = NSRange(location: 0, length: suffix.length)

        let lastOpen = Self.colorOpenPattern.matches(in: prefix as String, options: [], range: prefixRange).last
        let lastCloseBefore = Self.colorClosePattern.matches(in: prefix as String, options: [], range: prefixRange).last
        let firstCloseAfter = Self.colorClosePattern.firstMatch(in: suffix as String, options: [], range: suffixRange)
        let firstOpenAfter = Self.colorOpenPattern.firstMatch(in: suffix as String, options: [], range: suffixRange)

        if let open = lastOpen,
           NSMaxRange(open.range) == prefix.length,
           let close = firstCloseAfter,
           close.range.location == 0 {
            let oldOpenLength = open.range.length
            let openRange = NSRange(location: open.range.location, length: oldOpenLength)
            guard textView.shouldChangeText(in: openRange, replacementString: newOpen) else { return }
            textView.replaceCharacters(in: openRange, with: newOpen)
            textView.didChangeText()
            let delta = (newOpen as NSString).length - oldOpenLength
            let newRange = NSRange(location: range.location + delta, length: range.length)
            textView.setSelectedRange(newRange)
            textView.window?.makeFirstResponder(textView)
            updateSelection(from: textView)
            return
        }

        // Caso C: selección parcial dentro de un color existente → dividir el color anterior.
        if let open = lastOpen,
           NSMaxRange(open.range) <= range.location,
           (lastCloseBefore.map { NSMaxRange($0.range) } ?? 0) <= open.range.location,
           let close = firstCloseAfter,
           firstOpenAfter.map({ $0.range.location }) ?? Int.max >= NSMaxRange(close.range) {
            let oldOpen = prefix.substring(with: open.range)
            let oldClose = suffix.substring(with: close.range)
            let before = prefix.substring(with: NSRange(location: NSMaxRange(open.range), length: range.location - NSMaxRange(open.range)))
            let insideAfter = suffix.substring(with: NSRange(location: 0, length: close.range.location))

            let beforePart = before.isEmpty ? "" : oldOpen + before + oldClose
            let afterPart = insideAfter.isEmpty ? "" : oldOpen + insideAfter + oldClose
            let replacement = beforePart + newOpen + selected + closeTag + afterPart

            let globalStart = open.range.location
            let globalEnd = NSMaxRange(range) + NSMaxRange(close.range)
            let globalRange = NSRange(location: globalStart, length: globalEnd - globalStart)
            let newSelection = NSRange(
                location: globalStart + (beforePart as NSString).length + (newOpen as NSString).length,
                length: (selected as NSString).length
            )

            guard textView.shouldChangeText(in: globalRange, replacementString: replacement) else { return }
            textView.replaceCharacters(in: globalRange, with: replacement)
            textView.didChangeText()
            textView.setSelectedRange(newSelection)
            textView.window?.makeFirstResponder(textView)
            updateSelection(from: textView)
            return
        }

        // Caso D: texto sin color: envolver normal.
        wrapSelection(prefix: newOpen, suffix: closeTag)
    }

    private func replace(range: NSRange, with replacement: String, selectingInnerLength innerLength: Int, prefixLength: Int) {
        guard let textView else { return }
        guard textView.shouldChangeText(in: range, replacementString: replacement) else { return }
        textView.replaceCharacters(in: range, with: replacement)
        textView.didChangeText()
        let newRange = NSRange(location: range.location + prefixLength, length: innerLength)
        textView.setSelectedRange(newRange)
        textView.window?.makeFirstResponder(textView)
        updateSelection(from: textView)
    }
}

struct MarkdownTextView: NSViewRepresentable {
    @Binding var text: String
    var noteID: UUID
    var bridge: MarkdownEditorBridge

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView(frame: NSRect(x: 0, y: 0, width: 400, height: 400))
        let textView = RichPasteTextView(frame: scrollView.contentView.bounds)

        scrollView.documentView = textView
        scrollView.drawsBackground = false
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true
        scrollView.scrollerStyle = .overlay
        scrollView.borderType = .noBorder

        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.importsGraphics = false
        textView.allowsUndo = true
        textView.usesFindBar = true
        textView.isIncrementalSearchingEnabled = true

        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.textContainer?.containerSize = NSSize(width: scrollView.contentSize.width, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = true
        textView.textContainer?.lineFragmentPadding = 0

        configureAppearance(textView)
        textView.string = text
        textView.setSelectedRange(NSRange(location: 0, length: 0))

        context.coordinator.textView = textView
        context.coordinator.noteID = noteID
        bridge.textView = textView
        bridge.updateSelection(from: textView)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? RichPasteTextView else { return }
        bridge.textView = textView

        if context.coordinator.noteID != noteID {
            context.coordinator.noteID = noteID
            textView.string = text
            textView.undoManager?.removeAllActions()
            textView.setSelectedRange(NSRange(location: 0, length: 0))
            textView.scrollToBeginningOfDocument(nil)
            configureAppearance(textView)
            bridge.updateSelection(from: textView)
        } else if textView.string != text && !textView.hasMarkedText() {
            let selection = textView.selectedRange()
            textView.string = text
            let length = (text as NSString).length
            let location = min(selection.location, length)
            textView.setSelectedRange(NSRange(location: location, length: 0))
            bridge.updateSelection(from: textView)
        }
    }

    private func configureAppearance(_ textView: NSTextView) {
        let color = NSColor(calibratedWhite: 0.10, alpha: 1.0)
        let font = NSFont.monospacedSystemFont(ofSize: 13.5, weight: .regular)

        textView.font = font
        textView.textColor = color
        textView.backgroundColor = .clear
        textView.drawsBackground = false
        textView.insertionPointColor = color
        textView.selectedTextAttributes = [
            .backgroundColor: NSColor(calibratedRed: 0.20, green: 0.45, blue: 0.95, alpha: 0.22)
        ]
        textView.typingAttributes = [
            .font: font,
            .foregroundColor: color
        ]
        textView.textContainerInset = NSSize(width: 14, height: 12)

        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isAutomaticLinkDetectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false
        textView.smartInsertDeleteEnabled = false
    }

    final class Coordinator: NSObject, NSTextViewDelegate {
        var parent: MarkdownTextView
        weak var textView: NSTextView?
        var noteID: UUID?

        init(_ parent: MarkdownTextView) {
            self.parent = parent
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            if parent.text != textView.string {
                parent.text = textView.string
            }
            parent.bridge.updateSelection(from: textView)
        }

        func textViewDidChangeSelection(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            parent.bridge.updateSelection(from: textView)
        }
    }
}

/// NSTextView que convierte automáticamente el texto con formato pegado (Word, HTML, RTF) a Markdown.
final class RichPasteTextView: NSTextView {
    override func paste(_ sender: Any?) {
        if let markdown = RichTextToMarkdown.fromPasteboard(.general), !markdown.isEmpty {
            insertText(markdown, replacementRange: selectedRange())
            return
        }
        super.paste(sender)
    }
}
