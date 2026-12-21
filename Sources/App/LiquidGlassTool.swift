// SPDX-License-Identifier: GPL-3.0-only
//
//  LiquidGlassTool.swift
//  Liquid Glass: the native iOS glass switches (moved here from System Tweaks)
//  plus the X (Twitter) in-app glass redesign. Data-layer only — no injection,
//  no re-signing.
//

import SwiftUI

struct LiquidGlassTool: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @StateObject private var store = GlassStore()
    @EnvironmentObject private var sb: SpringBoardModel
    @EnvironmentObject private var app: AppModel

    @State private var expanded: Set<GlassCategory> = []
    @State private var query = ""
    @State private var confirmNoGlass = false
    @State private var previewHidden = false

    private var allGlassTweaks: [SBTweak] { SBCatalog.liquidGlassTweaks }

    /// Every domain touched by a tweak on this screen, so Apply covers the
    /// SwiftUI / chronod / Accessibility entries ported from GoldenNugget too.
    private var glassDomains: Set<PlistDomain> {
        Set(allGlassTweaks.map(\.domain))
    }

    var body: some View {
        List {
            warningSection
            noGlassSection
            categorizedGlassSection
            xSection
        }
        .safeAreaInset(edge: .top, spacing: 0) { pinnedPreview }
        .navigationTitle(L("Liquid Glass"))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: L("Search glass keys"))
        .themedScreenBackground(themeID)
        .task { if store.phase == .idle { await store.bootstrap() } }
        .task { await sb.load() }
        .refreshable { await store.bootstrap() }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(L("Apply")) { Task { await sb.apply(domains: glassDomains) } }
                    .fontWeight(.semibold)
                    .disabled(sb.busy || !sb.isDirty(for: glassDomains))
            }
        }
        .overlay { if sb.busy { BusyOverlay(title: sb.busyTitle, log: sb.log) } }
        .alert(L("Liquid Glass"), isPresented: Binding(
            get: { store.message != nil || store.errorText != nil },
            set: { if !$0 { store.message = nil; store.errorText = nil } }
        )) {
            Button(L("OK")) { store.message = nil; store.errorText = nil }
        } message: {
            Text(store.errorText ?? store.message ?? "")
        }
        .alert(Brand.name, isPresented: Binding(
            get: { sb.alertMessage != nil },
            set: { if !$0 { sb.alertMessage = nil; sb.suggestRespring = false } }
        )) {
            if sb.suggestRespring {
                Button(L("Refresh SpringBoard")) { sb.alertMessage = nil; sb.suggestRespring = false; app.respring() }
                Button(L("Later"), role: .cancel) { sb.alertMessage = nil; sb.suggestRespring = false }
            } else {
                Button(L("OK")) { sb.alertMessage = nil }
            }
        } message: {
            Text(sb.alertMessage ?? "")
        }
    }

    /// Live preview pinned under the navigation bar while scrolling.
    @ViewBuilder
    private var pinnedPreview: some View {
        VStack(spacing: 2) {
            if previewHidden {
                HStack {
                    Label(L("Live Preview"), systemImage: "eye")
                    Spacer()
                    Button(L("Show")) { previewHidden = false }
                }
                .font(.caption)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
            } else {
                previewView(compact: true)
                    .frame(height: 116)
                    .clipped()
                HStack {
                    Label(L("Live Preview"), systemImage: "eye")
                    Spacer()
                    Button(L("Hide")) { previewHidden = true }
                }
                .font(.caption2)
                .padding(.horizontal, 14)
                .padding(.bottom, 6)
            }
        }
        .background(.bar)
    }

    private func previewView(compact: Bool) -> some View {
        LiquidGlassPreview(
            disabled: sb.state["com.apple.SwiftUI.DisableSolarium"] ?? false,
            fallbackGray: (sb.state["SolariumForceFallback"] ?? false)
                || (sb.state["UISolariumForceFallback"] ?? false),
            dockGlassOff: sb.state["SBDisableGlassDock"] ?? false,
            dockSpecularOff: (sb.state["SBDisableDockSpecular"] ?? false)
                || (sb.state["SBDisableSpecularEverywhere"] ?? false),
            globalSpecularOff: sb.state["SBDisableSpecularEverywhere"] ?? false,
            shadowsOff: sb.state["SBExcludeAllClearGlassShadows"] ?? false,
            rimAlpha: sb.sliderValues["SolariumHighlightWhite"] ?? 0.38,
            compact: compact)
    }

    /// Visible compatibility note about iOS 27 behaviour.
    @ViewBuilder
    private var warningSection: some View {
        Section {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                Text(L("Some Liquid Glass keys don\'t take effect on iOS 27. Disable Liquid Glass and Solarium Fallback are the two most reliable switches; the Solarium HDR, outer refraction, build-check and specular toggles may be ignored depending on your build. Force-restart your device after applying."))
                    .font(.footnote)
            }
            .padding(.vertical, 2)
        }
    }

    /// One-tap preset that turns the whole glass stack off, including the
    /// floating tab bar.
    @ViewBuilder
    private var noGlassSection: some View {
        Section {
            Button(role: .destructive) {
                confirmNoGlass = true
            } label: {
                Label(L("Turn off all glass (preset)"), systemImage: "eye.slash")
                    .frame(maxWidth: .infinity)
                    .font(.headline)
            }
            .confirmationDialog(L("Turn off all glass?"), isPresented: $confirmNoGlass,
                                titleVisibility: .visible) {
                Button(L("Apply preset"), role: .destructive) { applyNoGlassPreset() }
            } message: {
                Text(L("Turns the glass keys off, including the floating tab bar. Tap Apply, then force-restart."))
            }
        } footer: {
            Text(L("One tap turns off Disable Liquid Glass, Fallback, dock/clock/buttons/Lock Screen/specular/shadow and the floating tab bar."))
                .font(.footnote)
        }
    }

    private func applyNoGlassPreset() {
        let keys = [
            "com.apple.SwiftUI.DisableSolarium", "SolariumForceFallback",
            "SBDisableGlassDock", "SBDisallowGlassTime", "SBDisallowGlassButtons",
            "SBDisallowGlassLockScreen", "SBDisableSpecularEverywhereUsingLSSAssertion",
            "SBDisableSpecularEverywhere", "SBDisableWidgetSpecular",
            "SBDisableDockSpecular", "SBDisableFolderSpecular",
            "SBExcludeAllClearGlassShadows", "SBExcludeDockShadow", "SBExcludeSearchShadow",
        ]
        let available = Set(SBCatalog.liquidGlassTweaks.map(\.key))
        for key in keys where available.contains(key) { sb.state[key] = true }
        if available.contains("UseFloatingTabBar") {
            sb.explicitState["UseFloatingTabBar"] = "false"
        }
        sb.alertMessage = "Preset đã bật trong bộ nhớ. Bấm Apply rồi force-restart thiết bị."
    }

    /// One collapsible section per purpose: what turns glass off, what changes
    /// its look, numeric tuning, widget-only keys and debug switches.
    @ViewBuilder
    private var categorizedGlassSection: some View {
        ForEach(GlassCategory.allCases.filter { $0 != .debug }) { category in
            let items = allGlassTweaks.filter { self.category(for: $0) == category && matches($0) }
            if !items.isEmpty {
                Section {
                    DisclosureGroup(isExpanded: expandedBinding(for: category)) {
                        ForEach(items) { tweak in
                            tweakRow(tweak)
                        }
                    } label: {
                        Label {
                            HStack {
                                Text(L(category.titleKey))
                                Spacer()
                                Text("\(items.count)")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: category.icon)
                        }
                    }
                } footer: {
                    Text(L(category.footerKey)).font(.footnote)
                }
            }
        }
    }

    private enum GlassCategory: String, CaseIterable, Identifiable {
        case disable, effects, tuning, widgets, debug

        var id: String { rawValue }

        var titleKey: String {
            switch self {
            case .disable: return "Turn Off & Fallback"
            case .effects: return "Glass Effects"
            case .tuning: return "Fine Tuning"
            case .widgets: return "Widgets"
            case .debug: return "Debug & Experimental"
            }
        }

        var footerKey: String {
            switch self {
            case .disable: return "Switches whose ON state removes or replaces Liquid Glass."
            case .effects: return "Switches that enable or change extra Glass behaviour."
            case .tuning: return "Numeric and text values; enable the row, then drag the slider."
            case .widgets: return "Keys read by chronod for widget glass."
            case .debug: return "Debug, test and unverified keys. Leave them off unless you are experimenting."
            }
        }

        var icon: String {
            switch self {
            case .disable: return "eye.slash"
            case .effects: return "camera.filters"
            case .tuning: return "slider.horizontal.3"
            case .widgets: return "square.grid.2x2"
            case .debug: return "ladybug"
            }
        }
    }

    private func category(for tweak: SBTweak) -> GlassCategory {
        if tweak.domain == .chronod { return .widgets }
        let key = tweak.key.lowercased()
        let title = tweak.titleKey.lowercased()
        if key.contains("debug") || key.contains("warning") || key.contains("experiment")
            || key.contains("hysteresis") || title.contains("debug") || title.contains("test")
            || title.contains("warning") || title.contains("threshold") || title.contains("hidden glass option") {
            return .debug
        }
        if tweak.slider != nil || tweak.textField { return .tuning }
        if key.contains("fallback") { return .disable }
        let offMarkers = ["disable", "disallow", "remove", "exclude", "suppress",
                          "hide", "stop", "flat", "limit"]
        if offMarkers.contains(where: { title.contains($0) }) { return .disable }
        return .effects
    }

    private func matches(_ tweak: SBTweak) -> Bool {
        guard !query.isEmpty else { return true }
        return tweak.titleKey.localizedCaseInsensitiveContains(query)
            || tweak.key.localizedCaseInsensitiveContains(query)
    }

    private func expandedBinding(for category: GlassCategory) -> Binding<Bool> {
        Binding(
            get: { !query.isEmpty || expanded.contains(category) },
            set: { if $0 { expanded.insert(category) } else { expanded.remove(category) } }
        )
    }

    /// One catalog row: text field / tri-state / toggle, plus a slider for
    /// numeric specs. Mirrors the row used by SpringBoardTool.
    @ViewBuilder
    private func tweakRow(_ tweak: SBTweak) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if tweak.textField {
                VStack(alignment: .leading, spacing: 6) {
                    Text(L(tweak.titleKey))
                    Text(L(tweak.detailKey)).font(.caption).foregroundStyle(.secondary)
                    TextField(L(tweak.placeholderKey ?? "Value"), text: textBinding(for: tweak.key))
                        .textFieldStyle(.roundedBorder)
                        .autocorrectionDisabled(true)
                }
            } else if tweak.explicitTriState {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L(tweak.titleKey))
                        Text(L(tweak.detailKey)).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    let triState = sb.explicitState[tweak.key] ?? "unset"
                    Button {
                        sb.explicitState[tweak.key] =
                            triState == "unset" ? "true" : (triState == "true" ? "false" : "unset")
                    } label: {
                        Text(verbatim: triState == "unset" ? "—" : triState)
                            .font(.caption.monospaced().weight(.semibold))
                            .frame(minWidth: 52)
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.capsule)
                    .tint(triState == "true" ? .green : (triState == "false" ? .red : .secondary))
                    .fixedSize()
                }
            } else {
                Toggle(isOn: boolBinding(for: tweak.key)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L(tweak.titleKey))
                        Text(L(tweak.detailKey)).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }
            if let spec = tweak.slider, sb.state[tweak.key] == true {
                HStack {
                    Slider(value: sliderBinding(for: tweak.key, spec: spec),
                           in: spec.minValue...spec.maxValue, step: spec.step)
                    Text(spec.isFloat
                         ? String(format: "%.2f", sb.sliderValues[tweak.key] ?? spec.defaultValue)
                             + (spec.unitKey.isEmpty ? "" : " " + L(spec.unitKey))
                         : "\(Int((sb.sliderValues[tweak.key] ?? spec.defaultValue).rounded())) \(L(spec.unitKey))")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: 64, alignment: .trailing)
                }
            }
        }
    }

    private func boolBinding(for key: String) -> Binding<Bool> {
        Binding(get: { sb.state[key] ?? false }, set: { sb.state[key] = $0 })
    }

    private func textBinding(for key: String) -> Binding<String> {
        Binding(get: { sb.textValues[key] ?? "" }, set: { sb.textValues[key] = $0 })
    }

    private func sliderBinding(for key: String, spec: SBSliderSpec) -> Binding<Double> {
        Binding(get: { sb.sliderValues[key] ?? spec.defaultValue }, set: { sb.sliderValues[key] = $0 })
    }

    /// X (Twitter) in-app Liquid Glass redesign.
    @ViewBuilder
    private var xSection: some View {
        switch store.phase {
        case .idle, .checking:
            Section("X") {
                HStack(spacing: 10) {
                    ProgressView()
                    Text(L("Checking installed apps…")).foregroundStyle(.secondary)
                }
            }
        case .needsAccess:
            Section("X") {
                Label(L("File access isn't set up yet."), systemImage: "lock.trianglebadge.exclamationmark")
                    .foregroundStyle(.orange)
                Text(L("Open Settings → Set Up Access and pick any folder under On My iPhone, or import a Sandbox Token. ReGlass tries to find one automatically first."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
        case .ready:
            Section {
                if store.available {
                    Toggle(isOn: Binding(
                        get: { store.enabled },
                        set: { v in Task { await store.setEnabled(v) } })) {
                        glassRow("xmark", .primary, store.name, store.detail)
                    }
                    .disabled(store.busy)
                } else {
                    Text(L("X not found, or never signed in.")).foregroundStyle(.secondary)
                }
            } header: {
                Text(store.name)
            } footer: {
                if store.available {
                    Text(L("Fully quit X before toggling, then force-restart your device so the system doesn't write the old values back."))
                        .font(.footnote)
                }
            }
        }
    }

    @ViewBuilder
    private func glassRow(_ icon: String, _ tint: Color, _ title: String, _ detail: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 28, height: 28)
                .samaeGlassSurface(cornerRadius: 7, tint: tint.opacity(0.25))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(.primary)
                if !detail.isEmpty { Text(detail).font(.caption).foregroundStyle(.secondary) }
            }
        }
        .padding(.vertical, 2)
    }
}
