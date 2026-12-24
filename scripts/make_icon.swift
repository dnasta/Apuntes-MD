#!/usr/bin/env swift
import AppKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

// Genera el icono original de "ApuntesMD": una tarjeta con # de Markdown y un lápiz.
// Uso: swift scripts/make_icon.swift <carpeta_appiconset>

let outputDirectory = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
    : URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("AppIcon.appiconset", isDirectory: true)

try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

func rgba(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(
        red: CGFloat((hex >> 16) & 0xFF) / 255,
        green: CGFloat((hex >> 8) & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255,
        alpha: alpha
    )
}

func roundedRect(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func fillRounded(_ ctx: CGContext, _ rect: CGRect, _ radius: CGFloat, _ color: CGColor) {
    ctx.addPath(roundedRect(rect, radius))
    ctx.setFillColor(color)
    ctx.fillPath()
}

func drawIcon(pixelSize: Int) -> CGImage? {
    let space = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: space,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }

    let scale = CGFloat(pixelSize) / 1024.0
    ctx.scaleBy(x: scale, y: scale)
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    ctx.interpolationQuality = .high

    // Fondo: squircle con degradado celeste -> índigo
    let bgRect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let bgPath = roundedRect(bgRect, 186)
    ctx.saveGState()
    ctx.addPath(bgPath)
    ctx.clip()

    let gradient = CGGradient(
        colorsSpace: space,
        colors: [rgba(0x62D2FF), rgba(0x4C7DF6), rgba(0x3B3FD8)] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    ctx.drawLinearGradient(
        gradient,
        start: CGPoint(x: 150, y: 920),
        end: CGPoint(x: 880, y: 110),
        options: []
    )

    // Brillo suave arriba a la izquierda
    let glow = CGGradient(
        colorsSpace: space,
        colors: [rgba(0xFFFFFF, 0.30), rgba(0xFFFFFF, 0.0)] as CFArray,
        locations: [0.0, 1.0]
    )!
    ctx.drawRadialGradient(
        glow,
        startCenter: CGPoint(x: 270, y: 850),
        startRadius: 0,
        endCenter: CGPoint(x: 270, y: 850),
        endRadius: 430,
        options: []
    )
    ctx.restoreGState()

    // Borde interior sutil
    ctx.addPath(bgPath)
    ctx.setStrokeColor(rgba(0xFFFFFF, 0.26))
    ctx.setLineWidth(7)
    ctx.strokePath()

    // Hoja de nota (ligeramente inclinada)
    ctx.saveGState()
    ctx.translateBy(x: 512, y: 512)
    ctx.rotate(by: -0.035)
    ctx.translateBy(x: -512, y: -512)

    let sheetRect = CGRect(x: 276, y: 196, width: 468, height: 612)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -20), blur: 42, color: rgba(0x101A52, 0.32))
    fillRounded(ctx, sheetRect, 36, rgba(0xFFFFFF))
    ctx.restoreGState()

    // Símbolo # de Markdown
    let font = NSFont.systemFont(ofSize: 152, weight: .heavy) as CTFont
    let attributes: [NSAttributedString.Key: Any] = [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): rgba(0x3D4FE0)
    ]
    let line = CTLineCreateWithAttributedString(NSAttributedString(string: "#", attributes: attributes))
    let glyphBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    ctx.saveGState()
    ctx.textPosition = CGPoint(
        x: 350 - glyphBounds.minX,
        y: 655 - glyphBounds.minY
    )
    CTLineDraw(line, ctx)
    ctx.restoreGState()

    // Líneas de texto
    let lineColor = rgba(0xD4DCF3)
    fillRounded(ctx, CGRect(x: 350, y: 548, width: 300, height: 21), 10.5, lineColor)
    fillRounded(ctx, CGRect(x: 350, y: 480, width: 250, height: 21), 10.5, lineColor)
    fillRounded(ctx, CGRect(x: 350, y: 412, width: 282, height: 21), 10.5, lineColor)
    fillRounded(ctx, CGRect(x: 350, y: 344, width: 205, height: 21), 10.5, lineColor)

    // Pequeños puntos de lista en azul
    for y in [548, 480, 412, 344] {
        ctx.addEllipse(in: CGRect(x: 314, y: CGFloat(y) + 3, width: 15, height: 15))
        ctx.setFillColor(rgba(0x5AB8FF))
        ctx.fillPath()
    }
    ctx.restoreGState()

    // Lápiz amarillo cruzándolo en diagonal
    ctx.saveGState()
    ctx.translateBy(x: 648, y: 318)
    ctx.rotate(by: .pi / 4)

    // Sombra del lápiz
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 22, color: rgba(0x101A52, 0.26))
    fillRounded(ctx, CGRect(x: -244, y: -38, width: 386, height: 76), 14, rgba(0xFFC83D))
    ctx.restoreGState()

    let halfHeight: CGFloat = 36

    // Goma
    fillRounded(ctx, CGRect(x: -250, y: -halfHeight, width: 52, height: halfHeight * 2), 13, rgba(0xFF6B82))

    // Virola metálica
    fillRounded(ctx, CGRect(x: -206, y: -halfHeight - 1, width: 38, height: halfHeight * 2 + 2), 6, rgba(0xD8DEEC))

    // Cuerpo
    fillRounded(ctx, CGRect(x: -174, y: -halfHeight, width: 320, height: halfHeight * 2), 10, rgba(0xFFC83D))
    // Franja clara
    fillRounded(ctx, CGRect(x: -160, y: 6, width: 294, height: 14), 7, rgba(0xFFFFFF, 0.34))
    // Borde inferior más oscuro
    fillRounded(ctx, CGRect(x: -160, y: -30, width: 294, height: 9), 4.5, rgba(0xE0A21E, 0.75))

    // Punta de madera
    ctx.beginPath()
    ctx.move(to: CGPoint(x: 146, y: -halfHeight))
    ctx.addLine(to: CGPoint(x: 146, y: halfHeight))
    ctx.addLine(to: CGPoint(x: 246, y: 0))
    ctx.closePath()
    ctx.setFillColor(rgba(0xF6DDB8))
    ctx.fillPath()

    // Mina de grafito
    ctx.beginPath()
    ctx.move(to: CGPoint(x: 214, y: -12.4))
    ctx.addLine(to: CGPoint(x: 214, y: 12.4))
    ctx.addLine(to: CGPoint(x: 246, y: 0))
    ctx.closePath()
    ctx.setFillColor(rgba(0x2B2F3F))
    ctx.fillPath()

    ctx.restoreGState()

    return ctx.makeImage()
}

let variants: [(name: String, pixels: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for variant in variants {
    guard let image = drawIcon(pixelSize: variant.pixels) else {
        fputs("No se pudo dibujar \(variant.name)\n", stderr)
        exit(1)
    }
    let url = outputDirectory.appendingPathComponent(variant.name)
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        fputs("No se pudo crear \(variant.name)\n", stderr)
        exit(1)
    }
    CGImageDestinationAddImage(destination, image, nil)
    if !CGImageDestinationFinalize(destination) {
        fputs("No se pudo guardar \(variant.name)\n", stderr)
        exit(1)
    }
}

print("Iconos generados en \(outputDirectory.path)")
