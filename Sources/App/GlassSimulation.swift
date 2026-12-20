// SPDX-License-Identifier: GPL-3.0-only
//
//  GlassSimulation.swift
//  A self-contained approximation of a Liquid Glass surface. Each catalog key
//  is mapped to one visual parameter by its name, so every setting can show a
//  before/after sample. This is a simulation, not Apple's renderer.
//

import SwiftUI

struct GlassSimParams {
    var blur: Double = 0
    var highlight: Double = 0.55
    var shadow: Double = 8
    var saturation: Double = 1
    var scale: Double = 1
    var offsetX: Double = 0
    var offsetY: Double = 0
    var tintOpacity: Double = 0.12
    var flat: Double = 0
    var gray: Double = 0
    var corner: Double = 16

    /// Parameter names that differ, for the callout list in the preview sheet.
    func changes(from old: GlassSimParams) -> [GlassSimChange] {
        var out: [GlassSimChange] = []
        func add(_ name: String, _ a: Double, _ b: Double) {
            guard abs(a - b) > 0.001 else { return }
            out.append(GlassSimChange(name: name,
                                      from: String(format: "%.2f", a),
                                      to: String(format: "%.2f", b)))
        }
        add("blur", old.blur, blur)
        add("highlight", old.highlight, highlight)
        add("shadow", old.shadow, shadow)
        add("saturation", old.saturation, saturation)
        add("scale", old.scale, scale)
        add("offsetX", old.offsetX, offsetX)
        add("offsetY", old.offsetY, offsetY)
        add("tint", old.tintOpacity, tintOpacity)
        add("flat", old.flat, flat)
        add("gray", old.gray, gray)
        add("corner", old.corner, corner)
        return out
    }
}

struct GlassSimChange: Identifiable {
    let name: String
    let from: String
    let to: String

    var id: String { name }
}

enum GlassSimulator {    /// Maps one key to a parameter change. `on` is the state being previewed,
    /// `sliderValue` the row's current numeric value (normalized internally).
    static func params(for tweak: SBTweak, on: Bool, sliderValue: Double? = nil,
                       text: String = "") -> GlassSimParams {
        var p = GlassSimParams()
        let key = tweak.key.lowercased()
        let title = tweak.titleKey.lowercased()
        let n: Double = {
            if let spec = tweak.slider, let value = sliderValue {
                let span = spec.maxValue - spec.minValue
                return span > 0 ? min(1, max(0, (value - spec.minValue) / span)) : 1
            }
            if tweak.textField, let value = Double(text) {
                return min(1, max(0, value))
            }
            return 1
        }()
        let removing = title.contains("remove") || title.contains("disable")
            || title.contains("suppress") || title.contains("hide")

        if key.contains("fallback") {
            p.gray = on ? 1 : 0
        } else if key.contains("disablesolarium") {
            p.flat = on ? 1 : 0
        } else if key.contains("specular") || key.contains("highlight") || key.contains("shine") {
            p.highlight = on ? (tweak.slider != nil ? n : (removing ? 0 : 0.95)) : 0.55
        } else if key.contains("shadow") {
            p.shadow = on ? (tweak.slider != nil ? n * 16 : 0) : 8
        } else if key.contains("blur") || key.contains("frost") || key.contains("diffusion") {
            p.blur = on ? n * 6 : 0
        } else if key.contains("opacity") {
            p.tintOpacity = on ? n : 0.12
        } else if key.contains("scale") {
            p.scale = 0.9 + (on ? n : 0) * 0.25
        } else if key.contains("translationx") || key.contains("rotationy") {
            p.offsetX = on ? (n - 0.5) * 14 : 0
        } else if key.contains("translationy") || key.contains("rotationx") {
            p.offsetY = on ? (n - 0.5) * 14 : 0
        } else if key.contains("depth") || key.contains("parallax") {
            p.scale = 0.9 + (on ? n : 0) * 0.2
        } else if key.contains("tint") || key.contains("color") || key.contains("hdr")
            || key.contains("luma") || key.contains("gain") {
            p.saturation = on ? 0.6 + n * 1.2 : 1
            p.tintOpacity = on ? 0.22 : 0.12
        } else if key.contains("chrome") || key.contains("corner") {
            p.corner = on ? 8 + n * 12 : 16
        } else if tweak.slider != nil {
            // No named parameter: still show the value moving the sample.
            p.scale = 0.9 + (on ? n : 0) * 0.2
            p.highlight = 0.3 + (on ? n : 0) * 0.5
        } else {
            p.highlight = on ? 0.95 : 0.55
            p.tintOpacity = on ? 0.24 : 0.12
        }
        // Every key must change something in the sample, even at a value that
        // maps exactly onto the default.
        if on, p.changes(from: GlassSimParams()).isEmpty {
            p.highlight = min(1, p.highlight + 0.15)
            p.tintOpacity = min(1, p.tintOpacity + 0.08)
        }
        return p
    }
}

/// Small glass sample rendered with plain SwiftUI from `GlassSimParams`.
struct GlassSimView: View {
    let params: GlassSimParams

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.95, green: 0.55, blue: 0.20),
                    Color(red: 0.60, green: 0.25, blue: 0.55),
                    Color(red: 0.15, green: 0.20, blue: 0.45),
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing)

            VStack(alignment: .leading, spacing: 7) {
                HStack(spacing: 7) {
                    Circle().fill(.white.opacity(0.9)).frame(width: 17, height: 17)
                    Text("Aa").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                    Spacer(minLength: 0)
                }
                Capsule().fill(.white.opacity(0.40)).frame(height: 5)
                Capsule().fill(.white.opacity(0.25)).frame(height: 5).padding(.trailing, 22)
                HStack {
                    Capsule().fill(.white.opacity(0.32)).frame(width: 40, height: 13)
                    Spacer(minLength: 0)
                    Circle().fill(.white.opacity(0.32)).frame(width: 13, height: 13)
                }
            }
            .padding(11)
            .frame(width: 140)
            .background(glass)
            .clipShape(RoundedRectangle(cornerRadius: CGFloat(params.corner), style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: CGFloat(params.shadow),
                    y: CGFloat(params.shadow / 2))
            .scaleEffect(CGFloat(params.scale))
            .offset(x: CGFloat(params.offsetX), y: CGFloat(params.offsetY))
            .saturation(params.saturation)
            .blur(radius: CGFloat(params.blur))
        }
        .frame(height: 150)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private var glass: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial)
            Rectangle().fill(Color.white.opacity(params.tintOpacity))
            Rectangle().fill(Color.gray.opacity(params.gray * 0.85))
            Rectangle().fill(Color.black.opacity(params.flat * 0.6))
            RoundedRectangle(cornerRadius: CGFloat(params.corner), style: .continuous)
                .strokeBorder(Color.white.opacity(params.highlight), lineWidth: 1.5)
        }
    }
}
