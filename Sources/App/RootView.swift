// SPDX-License-Identifier: GPL-3.0-only
//
//  RootView.swift
//  ReGlass root: Liquid Glass and Settings.
//

import SwiftUI

struct RootView: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @AppStorage(AppAppearance.key) private var appearance = AppAppearance.system.rawValue

    var body: some View {
        TabView {
            NavigationStack { LiquidGlassTool() }
                .tabItem { Label(L("Glass"), systemImage: "drop") }
            NavigationStack { SettingsView() }
                .tabItem { Label(L("Settings"), systemImage: "gearshape") }
        }
        .tint(AppThemeStore.theme(for: themeID).accent)
        .preferredColorScheme((AppAppearance(rawValue: appearance) ?? .system).colorScheme)
    }
}

/// App icon rendered as a small rounded logo for headers.
struct BrandMark: View {
    var size: CGFloat = 44
    var body: some View {
        Image("AppMark")
            .resizable()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.22, style: .continuous))
            .accessibilityHidden(true)
    }
}
