import Foundation
import AppKit
import CoreImage

enum InlinePiece {
    case text(String, hex: String?)
    case icon(String, mono: Bool)
    case graphic(String)
}

/// Soporte para iconos e imágenes extendidas:
///   <!--icon:nombre-->       icono de Bootstrap Icons (MIT) o archivo de Resources/iconos
///   <!--grafico:archivo-->   imagen copiada a la carpeta de assets de ApuntesMD
enum GraphicMarkdown {
    private static let directiveRegex = try! NSRegularExpression(
        pattern: "<!--\\s*(icon-mono|icon|grafico)\\s*:\\s*(.+?)\\s*-->",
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
                        result.append(.icon(name, mono: false))
                    } else if kind == "icon-mono" {
                        result.append(.icon(name, mono: true))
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

    private static let colorPalettes: [(String, String)] = [
        ("#FF5F6D", "#FFC371"),
        ("#36D1DC", "#5B86E5"),
        ("#8E2DE2", "#4A00E0"),
        ("#11998E", "#38EF7D"),
        ("#F7971E", "#FFD200"),
        ("#FC466B", "#3F5EFB"),
        ("#00C9FF", "#92FE9D"),
        ("#F857A6", "#FF5858"),
        ("#43CEA2", "#185A9D"),
        ("#EE0979", "#FF6A00"),
        ("#7F00FF", "#E100FF"),
        ("#00B4DB", "#0083B0"),
        ("#FF8008", "#FFC837"),
        ("#6A82FB", "#FC5C7D"),
        ("#02AAB0", "#00CDAC"),
        ("#C33764", "#1D2671")
    ]

    private static func stableHash(_ text: String) -> UInt64 {
        var hash: UInt64 = 1469598103934665603
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 1099511628211
        }
        return hash
    }

    /// Convierte un SVG monocromo de Bootstrap Icons (`currentColor`) en un icono
    /// con un degradado de color vivo y determinista según su nombre.
    static func colorizedSVG(_ svg: String, name: String) -> String {
        guard svg.contains("currentColor") else { return svg }
        let palette = colorPalettes[Int(stableHash(name) % UInt64(colorPalettes.count))]
        let first = palette.0
        let second = palette.1
        let defs = "<defs><linearGradient id=\"apuntesmd-grad\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\"><stop offset=\"0%\" stop-color=\"\(first)\"/><stop offset=\"100%\" stop-color=\"\(second)\"/></linearGradient></defs>"

        var result = svg
        if let svgTag = result.range(of: "<svg"),
           let close = result[svgTag.lowerBound...].firstIndex(of: ">") {
            result.insert(contentsOf: defs, at: result.index(after: close))
        }
        result = result.replacingOccurrences(of: "fill=\"currentColor\"", with: "fill=\"url(#apuntesmd-grad)\"")
        result = result.replacingOccurrences(of: "stroke=\"currentColor\"", with: "stroke=\"\(second)\"")
        result = result.replacingOccurrences(of: "currentColor", with: first)
        return result
    }

    static func iconImage(named name: String, pointSize: CGFloat, mono: Bool = false) -> NSImage? {
        let key = "icon:\(name):\(Int(round(pointSize * 10))):\(mono ? "mono" : "color")" as NSString
        if let cached = imageCache.object(forKey: key) {
            return cached
        }

        let source: NSImage?
        if let svg = icons[name] {
            let processed: String
            if mono {
                processed = svg.replacingOccurrences(of: "currentColor", with: "#1f2328")
            } else {
                processed = colorizedSVG(svg, name: name)
            }
            source = NSImage(data: Data(processed.utf8))
        } else {
            let url = SharedNoteStorage.assetsDirectoryURL.appendingPathComponent(name)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            if name.lowercased().hasSuffix(".svg"),
               let svgText = try? String(contentsOf: url, encoding: .utf8),
               svgText.contains("currentColor") {
                let processed = mono
                    ? svgText.replacingOccurrences(of: "currentColor", with: "#1f2328")
                    : colorizedSVG(svgText, name: name)
                source = NSImage(data: Data(processed.utf8))
            } else {
                var loaded = NSImage(contentsOf: url)
                if mono, let grayscale = grayscaleCopy(loaded) {
                    loaded = grayscale
                }
                source = loaded
            }
        }

        guard let source, let resized = resizedCopy(source, fitting: CGSize(width: pointSize, height: pointSize), upscale: true) else {
            return nil
        }
        imageCache.setObject(resized, forKey: key)
        return resized
    }

    private static func grayscaleCopy(_ image: NSImage?) -> NSImage? {
        guard let image, let tiff = image.tiffRepresentation, let ciImage = CIImage(data: tiff),
              let filter = CIFilter(name: "CIColorControls") else { return image }
        filter.setValue(ciImage, forKey: kCIInputImageKey)
        filter.setValue(0.0, forKey: kCIInputSaturationKey)
        guard let output = filter.outputImage else { return image }
        let context = CIContext()
        guard let cgImage = context.createCGImage(output, from: output.extent) else { return image }
        return NSImage(cgImage: cgImage, size: image.size)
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
