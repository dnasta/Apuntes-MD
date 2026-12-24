import AppKit
import SwiftUI

struct MarkdownTextView: NSViewRepresentable {
    @Binding var text: String
    var noteID: UUID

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
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.parent = self
        guard let textView = scrollView.documentView as? RichPasteTextView else { return }

        if context.coordinator.noteID != noteID {
            context.coordinator.noteID = noteID
            textView.string = text
            textView.undoManager?.removeAllActions()
            textView.setSelectedRange(NSRange(location: 0, length: 0))
            textView.scrollToBeginningOfDocument(nil)
            configureAppearance(textView)
        } else if textView.string != text && !textView.hasMarkedText() {
            let selection = textView.selectedRange()
            textView.string = text
            let length = (text as NSString).length
            let location = min(selection.location, length)
            textView.setSelectedRange(NSRange(location: location, length: 0))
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
