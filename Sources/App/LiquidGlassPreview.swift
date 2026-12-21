// SPDX-License-Identifier: GPL-3.0-only
//
//  LiquidGlassPreview.swift
//  Live preview of the glass switches: a notification banner, action buttons
//  and a floating tab bar on a sample wallpaper. Rim highlights, fallback,
//  dock glass, specular and shadow react to the catalog state.
//

import SwiftUI

struct LiquidGlassPreview: View {
    var disabled: Bool = false
    var fallbackGray: Bool = false
    var dockGlassOff: Bool = false
    var dockSpecularOff: Bool = false
    var globalSpecularOff: Bool = false
    var shadowsOff: Bool = false
    var rimAlpha: Double = 0.38
    /// Shorter variant for the pinned header: banner and tab bar only.
    var compact: Bool = false

    private let tabIcons = ["house.fill", "magnifyingglass", "plus", "person.fill"]

    private var bannerRim: Double {
        (disabled || fallbackGray || globalSpecularOff) ? 0 : max(0.08, min(0.85, rimAlpha))
    }

    private var dockRim: Double {
        (disabled || fallbackGray || dockGlassOff || dockSpecularOff)
            ? 0 : max(0.08, min(0.85, rimAlpha))
    }

    var body: some View {
        VStack(spacing: compact ? 10 : 16) {
            HStack(spacing: 12) {
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color.blue.gradient, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(L("App Notification")).font(.subheadline.weight(.semibold))
                    Text(L("This is a notification!")).font(.caption).opacity(0.9)
                }
                Spacer(minLength: 0)
            }
            .padding(compact ? 9 : 13)
            .background { surfaceFill(isDock: false, cornerRadius: 22, rimOpacity: bannerRim) }
            .shadow(color: .black.opacity(shadowsOff ? 0 : 0.22), radius: 10, y: 5)

            if !compact {
                HStack {
                Image(systemName: "flashlight.off.fill")
                    .resizable().scaledToFit()
                    .frame(width: 22, height: 22).padding(10)
                    .background { surfaceFill(isDock: false, cornerRadius: 999, rimOpacity: bannerRim) }
                    .shadow(color: .black.opacity(shadowsOff ? 0 : 0.18), radius: 6, y: 3)
                Spacer()
                Image(systemName: "camera.fill")
                    .resizable().scaledToFit()
                    .frame(width: 22, height: 22).padding(10)
                    .background { surfaceFill(isDock: false, cornerRadius: 999, rimOpacity: bannerRim) }
                    .shadow(color: .black.opacity(shadowsOff ? 0 : 0.18), radius: 6, y: 3)
            }
            .padding(.horizontal, 26)
            }

            HStack(spacing: 24) {
                ForEach(tabIcons, id: \.self) { icon in
                    Image(systemName: icon)
                        .font(.system(size: 18, weight: .semibold))
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 11)
            .background { surfaceFill(isDock: true, cornerRadius: 999, rimOpacity: dockRim) }
            .shadow(color: .black.opacity(shadowsOff ? 0 : 0.22), radius: 10, y: 5)

            if !compact {
                Capsule().frame(width: 145, height: 4)
            }
        }
        .foregroundStyle(.white)
        .padding(.horizontal, compact ? 12 : 16)
        .padding(.top, compact ? 8 : 16)
        .padding(.bottom, compact ? 8 : 10)
        .background(previewBackground)
        .animation(.easeInOut(duration: 0.2), value: disabled)
        .animation(.easeInOut(duration: 0.2), value: fallbackGray)
        .animation(.easeInOut(duration: 0.2), value: dockGlassOff)
        .animation(.easeInOut(duration: 0.2), value: dockSpecularOff)
        .animation(.easeInOut(duration: 0.2), value: globalSpecularOff)
        .animation(.easeInOut(duration: 0.2), value: shadowsOff)
    }

    @ViewBuilder
    private func surfaceFill(isDock: Bool, cornerRadius: CGFloat, rimOpacity: Double) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if fallbackGray {
            shape.fill(Color(uiColor: .systemGray).opacity(0.88))
        } else if disabled || (isDock && dockGlassOff) {
            shape.fill(.ultraThinMaterial)
        } else {
            shape
                .fill(.ultraThinMaterial.opacity(0.75))
                .overlay(
                    shape.fill(
                        LinearGradient(
                            colors: [.white.opacity(0.22), .white.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                )
                .overlay(
                    shape.strokeBorder(
                        LinearGradient(
                            colors: [
                                .white.opacity(rimOpacity * 1.4),
                                .white.opacity(rimOpacity * 0.25),
                                .white.opacity(rimOpacity * 0.9),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: rimOpacity > 0 ? 1.25 : 0
                    )
                )
        }
    }

    /// Prefer the "solarium" image when the asset is bundled; otherwise fall
    /// back to a muted gradient so the preview is always readable.
    @ViewBuilder
    private var previewBackground: some View {
        if UIImage(named: "solarium") != nil {
            Image("solarium").resizable().scaledToFill().brightness(-0.1)
        } else {
            LinearGradient(
                colors: [
                    Color(red: 0.18, green: 0.26, blue: 0.32),
                    Color(red: 0.48, green: 0.42, blue: 0.36),
                    Color(red: 0.82, green: 0.68, blue: 0.48),
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing)
                .brightness(-0.05)
        }
    }
}
