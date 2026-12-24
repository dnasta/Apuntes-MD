import SwiftUI
import Foundation

struct ColorWheelPicker: View {
    @Binding var hexColor: String
    @Environment(\.dismiss) private var dismiss
    var onApply: (String) -> Void

    @State private var hue: Double = 0
    @State private var saturation: Double = 1
    @State private var brightness: Double = 1

    private let wheelSize: CGFloat = 190

    var body: some View {
        VStack(spacing: 14) {
            Text("Selector de color")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.black.opacity(0.82))

            ZStack {
                Circle()
                    .fill(
                        AngularGradient(
                            gradient: Gradient(colors: (0...12).map {
                                Color(hue: Double($0) / 12.0, saturation: 1, brightness: 1)
                            }),
                            center: .center
                        )
                    )

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.white, Color.white.opacity(0)],
                            center: .center,
                            startRadius: 0,
                            endRadius: wheelSize / 2
                        )
                    )

                Circle()
                    .fill(Color.black.opacity(1 - brightness))

                Circle()
                    .strokeBorder(Color.black.opacity(0.12), lineWidth: 1)

                Circle()
                    .fill(currentColor)
                    .frame(width: 16, height: 16)
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white, lineWidth: 2.5)
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color.black.opacity(0.3), lineWidth: 1)
                    )
                    .position(indicatorPosition)
                    .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
            }
            .frame(width: wheelSize, height: wheelSize)
            .contentShape(Circle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        updateFromWheel(location: value.location)
                    }
            )

            HStack(spacing: 8) {
                Image(systemName: "sun.min")
                Slider(value: $brightness, in: 0.05...1)
                    .onChange(of: brightness) { _, _ in
                        syncHexFromHSB()
                    }
                Image(systemName: "sun.max")
            }
            .font(.system(size: 11))
            .foregroundStyle(.black.opacity(0.5))

            HStack(spacing: 8) {
                Circle()
                    .fill(currentColor)
                    .frame(width: 24, height: 24)
                    .overlay(Circle().strokeBorder(Color.black.opacity(0.15), lineWidth: 1))

                TextField("#rrggbb", text: $hexColor)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12, design: .monospaced))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Color.black.opacity(0.05), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .onChange(of: hexColor) { _, newValue in
                        if newValue.lowercased() != currentHex.lowercased(),
                           let normalized = ColorMarkdown.normalizedHex(newValue) {
                            loadFromHex(normalized)
                        }
                    }
                    .onSubmit {
                        applyCurrent()
                    }

                Button("Aplicar color") {
                    applyCurrent()
                }
                .buttonStyle(.plain)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.black.opacity(0.82))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.07), in: Capsule())
            }
        }
        .padding(16)
        .frame(width: 258)
        .background(Color.white)
        .preferredColorScheme(.light)
        .onAppear {
            loadFromHex(hexColor)
        }
    }

    // MARK: - Estado y geometría

    private var currentColor: Color {
        Color(.sRGB, red: rgb.red, green: rgb.green, blue: rgb.blue, opacity: 1)
    }

    private var currentHex: String {
        String(
            format: "#%02x%02x%02x",
            Int(round(rgb.red * 255)),
            Int(round(rgb.green * 255)),
            Int(round(rgb.blue * 255))
        )
    }

    private var rgb: (red: Double, green: Double, blue: Double) {
        let h = ((hue.truncatingRemainder(dividingBy: 1)) + 1).truncatingRemainder(dividingBy: 1)
        let i = floor(h * 6)
        let f = h * 6 - i
        let p = brightness * (1 - saturation)
        let q = brightness * (1 - f * saturation)
        let t = brightness * (1 - (1 - f) * saturation)
        switch Int(i) % 6 {
        case 0: return (brightness, t, p)
        case 1: return (q, brightness, p)
        case 2: return (p, brightness, t)
        case 3: return (p, q, brightness)
        case 4: return (t, p, brightness)
        default: return (brightness, p, q)
        }
    }

    private var indicatorPosition: CGPoint {
        let radius = wheelSize / 2
        let sat = min(max(saturation, 0), 1)
        let angle = hue * 2 * .pi
        return CGPoint(
            x: radius + cos(angle) * radius * sat,
            y: radius + sin(angle) * radius * sat
        )
    }

    private func updateFromWheel(location: CGPoint) {
        let radius = wheelSize / 2
        let dx = Double(location.x) - Double(radius)
        let dy = Double(location.y) - Double(radius)
        let distance = hypot(dx, dy)
        saturation = min(1, distance / Double(radius))
        var angle = atan2(dy, dx) / (2 * .pi)
        if angle < 0 { angle += 1 }
        hue = angle
        syncHexFromHSB()
    }

    private func syncHexFromHSB() {
        let newHex = currentHex
        if hexColor != newHex {
            hexColor = newHex
        }
    }

    private func loadFromHex(_ raw: String) {
        guard let normalized = ColorMarkdown.normalizedHex(raw) else { return }
        var hex = String(normalized.dropFirst())
        if hex.count == 3 {
            hex = hex.map { String(repeating: String($0), count: 2) }.joined()
        }
        guard hex.count >= 6, let value = UInt64(hex.prefix(6), radix: 16) else { return }
        let r = Double((value >> 16) & 0xFF) / 255
        let g = Double((value >> 8) & 0xFF) / 255
        let b = Double(value & 0xFF) / 255

        let maxValue = max(r, g, b)
        let minValue = min(r, g, b)
        let delta = maxValue - minValue

        brightness = maxValue
        saturation = maxValue == 0 ? 0 : delta / maxValue

        if delta == 0 {
            hue = 0
        } else if maxValue == r {
            hue = ((g - b) / delta).truncatingRemainder(dividingBy: 6) / 6
        } else if maxValue == g {
            hue = (((b - r) / delta) + 2) / 6
        } else {
            hue = (((r - g) / delta) + 4) / 6
        }
        if hue < 0 { hue += 1 }
    }

    private func applyCurrent() {
        let hex = ColorMarkdown.normalizedHex(hexColor) ?? currentHex
        hexColor = hex
        onApply(hex)
        dismiss()
    }
}
