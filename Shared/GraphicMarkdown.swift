import Foundation
import AppKit

enum InlinePiece {
    case text(String, hex: String?)
    case icon(String)
    case graphic(String)
}

/// Soporte para iconos e imágenes extendidas:
///   <!--icon:nombre-->       icono de Bootstrap Icons (MIT) o archivo de Resources/iconos
///   <!--grafico:archivo-->   imagen copiada a la carpeta de assets de ApuntesMD
enum GraphicMarkdown {
    private static let directiveRegex = try! NSRegularExpression(
        pattern: "<!--\\s*(icon|grafico)\\s*:\\s*(.+?)\\s*-->",
        options: [.caseInsensitive]
    )

    private static let icons: [String: String] = {
        guard let url = Bundle.main.url(forResource: "BootstrapIcons", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let icons = object["icons"] as? [String: String] else {
            return [:]
        }
        return icons
    }()

    private static let imageCache = NSCache<NSString, NSImage>()

    static func bootstrapIconNames() -> [String] {
        icons.keys.sorted()
    }

    static func isBootstrapIcon(_ name: String) -> Bool {
        icons[name] != nil
    }

    static func pieces(from segments: [ColorSegment]) -> [InlinePiece] {
        var result: [InlinePiece] = []
        for segment in segments {
            let text = segment.text
            let nsText = text as NSString
            let fullRange = NSRange(location: 0, length: nsText.length)
            let matches = directiveRegex.matches(in: text, options: [], range: fullRange)
            guard !matches.isEmpty else {
                if !text.isEmpty {
                    result.append(.text(text, hex: segment.hex))
                }
                continue
            }

            var cursor = 0
            for match in matches {
                if match.range.location > cursor {
                    let plain = nsText.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
                    if !plain.isEmpty {
                        result.append(.text(plain, hex: segment.hex))
                    }
                }
                let kind = nsText.substring(with: match.range(at: 1)).lowercased()
                let name = nsText.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
                if !name.isEmpty {
                    if kind == "icon" {
                        result.append(.icon(name))
                    } else {
                        result.append(.graphic(name))
                    }
                }
                cursor = NSMaxRange(match.range)
            }

            if cursor < nsText.length {
                let tail = nsText.substring(with: NSRange(location: cursor, length: nsText.length - cursor))
                if !tail.isEmpty {
                    result.append(.text(tail, hex: segment.hex))
                }
            }
        }
        return result
    }

    static func removingDirectives(from source: String) -> String {
        let range = NSRange(location: 0, length: (source as NSString).length)
        return directiveRegex.stringByReplacingMatches(in: source, options: [], range: range, withTemplate: "")
    }

    // MARK: - Imágenes

    static func iconImage(named name: String, pointSize: CGFloat) -> NSImage? {
        let key = "icon:\(name):\(Int(round(pointSize * 10)))" as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }

        let source: NSImage?
        if let svg = icons[name] {
            source = NSImage(data: Data(svg.utf8))
        } else {
            let url = SharedNoteStorage.assetsDirectoryURL.appendingPathComponent(name)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            source = NSImage(contentsOf: url)
        }

        guard let source, let resized = resizedCopy(source, fitting: CGSize(width: pointSize, height: pointSize), upscale: true) else {
            return nil
        }
        imageCache.setObject(resized, forKey: key)
        return resized
    }

    static func graphicImage(named name: String, maxWidth: CGFloat, maxHeight: CGFloat) -> NSImage? {
        let key = "grafico:\(name):\(Int(round(maxWidth))):\(Int(round(maxHeight)))" as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }

        let url = SharedNoteStorage.assetsDirectoryURL.appendingPathComponent(name)
        guard FileManager.default.fileExists(atPath: url.path),
              let source = NSImage(contentsOf: url),
              let resized = resizedCopy(source, fitting: CGSize(width: maxWidth, height: maxHeight), upscale: true) else {
            return nil
        }
        imageCache.setObject(resized, forKey: key)
        return resized
    }

    private static func resizedCopy(_ image: NSImage, fitting bounds: CGSize, upscale: Bool) -> NSImage? {
        let original = image.size
        guard original.width > 0, original.height > 0, bounds.width > 0, bounds.height > 0 else { return nil }
        var scale = min(bounds.width / original.width, bounds.height / original.height)
        if !upscale { scale = min(scale, 1) }
        let newSize = NSSize(width: max(1, original.width * scale), height: max(1, original.height * scale))
        let copy = image.copy() as? NSImage ?? image
        copy.size = newSize
        return copy
    }
}
