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
    @State private var previewTweak: SBTweak?

    private var allGlassTweaks: [SBTweak] { SBCatalog.liquidGlassTweaks }

    /// Every domain touched by a tweak on this screen, so Apply covers the
    /// SwiftUI / chronod / Accessibility entries ported from GoldenNugget too.
    private var glassDomains: Set<PlistDomain> {
        Set(allGlassTweaks.map(\.domain))
    }

    private var disableGlassBinding: Binding<Bool> {
        Binding(get: { sb.state["com.apple.SwiftUI.DisableSolarium"] ?? false },
                set: { sb.state["com.apple.SwiftUI.DisableSolarium"] = $0 })
    }
    private var fallbackBinding: Binding<Bool> {
        Binding(get: { sb.state["SolariumForceFallback"] ?? false },
                set: { sb.state["SolariumForceFallback"] = $0 })
    }

    var body: some View {
        List {
            previewSection
            warningSection
            categorizedGlassSection
            xSection
        }
        .navigationTitle(L("Liquid Glass"))
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
        .task { if store.phase == .idle { await store.bootstrap() } }
        .task { await sb.load() }
        .refreshable { await store.bootstrap() }
        .sheet(item: $previewTweak) { tweak in
            GlassTweakPreviewSheet(tweak: tweak, model: sb,
                                   now: sb.diskValues[tweak.key] ?? "?",
                                   next: desiredDescription(for: tweak))
        }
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

    /// Live preview of what Disable / Fallback do to a notification and two
    /// action buttons on a sample wallpaper.
    @ViewBuilder
    private var previewSection: some View {
        Section {
            LiquidGlassPreview(lgDisabled: disableGlassBinding, lgFallback: fallbackBinding)
                .listRowInsets(EdgeInsets())
        } header: {
            Label(L("Preview"), systemImage: "eye")
        }
        .themedCard()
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
        .themedCard()
    }

    /// One collapsible section per purpose: what turns glass off, what changes
    /// its look, numeric tuning, widget-only keys and debug switches.
    @ViewBuilder
    private var categorizedGlassSection: some View {
        ForEach(GlassCategory.allCases) { category in
            let items = allGlassTweaks.filter { self.category(for: $0) == category }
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
                .themedCard()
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
            case .effects: return "sparkles"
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

    private func expandedBinding(for category: GlassCategory) -> Binding<Bool> {
        Binding(
            get: { expanded.contains(category) },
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
            statePreview(tweak)
        }
    }

    /// Per-setting preview: approximate glass sample plus the value currently
    /// on disk and the value Apply will write.
    @ViewBuilder
    private func statePreview(_ tweak: SBTweak) -> some View {
        let now = sb.diskValues[tweak.key] ?? "?"
        let next = desiredDescription(for: tweak)
        Button {
            previewTweak = tweak
        } label: {
            HStack(alignment: .center, spacing: 10) {
                GlassTweakSwatch(tweak: tweak, on: sb.state[tweak.key] ?? false)
                    .frame(width: 46, height: 30)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text("≈").foregroundStyle(.secondary)
                        Text("now").foregroundStyle(.secondary)
                        Text(now).monospacedDigit()
                        if let next, next != now {
                            Image(systemName: "arrow.right").font(.system(size: 8))
                                .foregroundStyle(.secondary)
                            Text(next).monospacedDigit().foregroundStyle(Color.accentColor)
                        }
                    }
                    .font(.caption2)
                    Text("\(tweak.domain.fileName) · \(tweak.key)")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.vertical, 2)
    }

    /// What Apply will write for this row with the current selection.
    private func desiredDescription(for tweak: SBTweak) -> String? {
        if tweak.textField {
            let text = sb.textValues[tweak.key] ?? ""
            return text.isEmpty ? "(empty)" : text
        }
        if tweak.explicitTriState { return sb.explicitState[tweak.key] ?? "unset" }
        if sb.state[tweak.key] == true {
            if let spec = tweak.slider {
                let value = sb.sliderValues[tweak.key] ?? spec.defaultValue
                return spec.isFloat ? String(format: "%.2f", value) : "\(Int(value.rounded()))"
            }
            return "\(tweak.onValue ?? true)"
        }
        return (tweak.slider == nil && tweak.onValue == nil) ? "false" : "not set"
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
            .themedCard()
        case .needsAccess:
            Section("X") {
                Label(L("File access isn't set up yet."), systemImage: "lock.trianglebadge.exclamationmark")
                    .foregroundStyle(.orange)
                Text(L("Open Settings → Set Up Access and pick any folder under On My iPhone, or import a Sandbox Token. Samae tries to find one automatically first."))
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .themedCard()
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
            .themedCard()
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

/// Tiny approximate glass sample for a catalog row: flat when Liquid Glass is
/// disabled, gray for a fallback key, dimmer highlight for specular keys.
private struct GlassTweakSwatch: View {
    let tweak: SBTweak
    let on: Bool

    private var isFlat: Bool { on && tweak.key == "com.apple.SwiftUI.DisableSolarium" }
    private var isFallback: Bool { on && tweak.key.lowercased().contains("fallback") }
    private var highlight: Double {
        guard on else { return 0.35 }
        let key = tweak.key.lowercased()
        if key.contains("specular") || key.contains("highlight") || key.contains("shine") {
            return 0.0
        }
        return 0.35
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: [.orange, .purple, .blue],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Text("Aa").font(.caption2.weight(.semibold)).foregroundStyle(.white)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay { surface }
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    @ViewBuilder
    private var surface: some View {
        if isFlat {
            Color.black.opacity(0.55)
        } else if isFallback {
            Color(.systemGray).opacity(0.85)
        } else if #available(iOS 26.0, *) {
            Color.clear.samaeGlassSurface(cornerRadius: 8, tint: .white.opacity(highlight))
        } else {
            Color.white.opacity(highlight * 0.4)
        }
    }
}

/// Simulated before/after sample for one setting, plus its on-disk value and
/// the value Apply will write. The images come from GlassSimView, a plain
/// SwiftUI approximation driven by the key name - not Apple's renderer.
private struct GlassTweakPreviewSheet: View {
    let tweak: SBTweak
    @ObservedObject var model: SpringBoardModel
    let now: String
    let next: String?
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @Environment(\.dismiss) private var dismiss

    private var currentOn: Bool {
        if tweak.textField { return !(model.textValues[tweak.key] ?? "").isEmpty }
        if tweak.explicitTriState { return (model.explicitState[tweak.key] ?? "unset") == "true" }
        return model.state[tweak.key] ?? false
    }

    private var targetOn: Bool { !currentOn }

    private func sim(on: Bool) -> GlassSimParams {
        GlassSimulator.params(for: tweak, on: on,
                              sliderValue: model.sliderValues[tweak.key],
                              text: model.textValues[tweak.key] ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(L(tweak.titleKey)).font(.headline)
                    Text(L(tweak.detailKey)).font(.footnote).foregroundStyle(.secondary)

                    HStack(alignment: .top, spacing: 10) {
                        previewPair(title: L("Before"), params: sim(on: currentOn))
                        previewPair(title: targetOn ? L("After turning on") : L("After turning off"),
                                    params: sim(on: targetOn))
                    }

                    let changes = sim(on: targetOn).changes(from: sim(on: currentOn))
                    if !changes.isEmpty {
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(changes) { change in
                                HStack {
                                    Text(change.name)
                                    Spacer(minLength: 0)
                                    Text("\(change.from) → \(change.to)")
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                }
                                .font(.caption)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        LabeledContent(L("On disk"), value: now)
                        if let next {
                            LabeledContent(L("After Apply"), value: next)
                        }
                        Text("\(tweak.domain.fileName) · \(tweak.key)")
                            .font(.caption2.monospaced())
                            .foregroundStyle(.secondary)
                    }
                    .font(.caption)

                    Text(L("Approximate simulation built from the key name - not Apple's actual renderer."))
                        .font(.footnote).foregroundStyle(.orange)
                }
                .padding()
            }
            .navigationTitle(L("Preview"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L("Done")) { dismiss() }
                }
            }
            .themedScreenBackground(themeID)
        }
    }

    @ViewBuilder
    private func previewPair(title: String, params: GlassSimParams) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
            GlassSimView(params: params)
        }
    }
}
