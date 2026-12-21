// SPDX-License-Identifier: GPL-3.0-only
//
//  SettingsView.swift
//  ReGlass settings: access, appearance, language and license.
//

import SwiftUI
import UIKit

struct SettingsView: View {
    @EnvironmentObject private var model: AppModel
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @AppStorage(AppAppearance.key) private var appearance = AppAppearance.system.rawValue
    @AppStorage(PlistStore.reassertDefaultsKey) private var reassertWrites = false
    @AppStorage("Samae.language") private var language = ""
    @State private var showCarrierPicker = false

    /// Code → native display name. "" means follow the system language.
    private let languages: [(code: String, name: String)] = [
        ("", L("System Default")),
        ("en", "English"),
        ("vi", "Tiếng Việt"),
        ("ar", "العربية"),
        ("zh-Hans", "简体中文"),
        ("zh-Hant", "繁體中文"),
        ("ja", "日本語"),
        ("ru", "Русский"),
        ("fr", "Français"),
        ("de", "Deutsch"),
        ("es", "Español"),
        ("hi", "हिन्दी"),
    ]

    var body: some View {
        List {
            Section {
                VStack(spacing: 10) {
                    BrandMark(size: 96)
                        .shadow(color: .black.opacity(0.15), radius: 10, y: 5)
                    Text(Brand.name)
                        .font(.largeTitle.weight(.bold))
                    Text(L("Liquid Glass control panel"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.vertical, 14)
            }
            .themedCard()

            Section {
                Button {
                    showCarrierPicker = true
                } label: {
                    ToolRow(icon: model.accessReady ? "checkmark.shield.fill" : "folder.badge.plus",
                            tint: model.accessReady ? .green : .orange,
                            title: model.accessReady ? L("Access Connected") : L("Set Up Access"),
                            detail: model.carrierDetail)
                }
                .sheet(isPresented: $showCarrierPicker) {
                    CarrierFolderPicker { url in
                        model.setCarrier(url)
                    }
                    .ignoresSafeArea()
                }
                Button {
                    model.testAccess()
                } label: {
                    ToolRow(icon: "stethoscope", tint: .blue,
                            title: L("Test Access"),
                            detail: L("Check the exploit against system folders"))
                }
                NavigationLink {
                    SandboxTokenView()
                } label: {
                    ToolRow(icon: "key.horizontal.fill", tint: .teal,
                            title: L("Sandbox Token"),
                            detail: L("Run under any Bundle ID with a blobswap token"))
                }
            } header: {
                Label(L("Access"), systemImage: "lock.open")
            } footer: {
                if !model.accessReady {
                    Text(L("Pick any folder under On My iPhone. ReGlass only uses its FileProvider identifier; its contents are never read."))
                        .font(.footnote)
                }
            }
            .themedCard()

            Section {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(AppThemeStore.all) { theme in
                            Button {
                                themeID = theme.id
                            } label: {
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(LinearGradient(colors: theme.swatch,
                                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                                        .frame(width: 52, height: 52)
                                        .shadow(color: theme.accent.opacity(themeID == theme.id ? 0.5 : 0.2),
                                                radius: themeID == theme.id ? 7 : 3, y: 2)
                                        .overlay(Circle().strokeBorder(themeID == theme.id ? theme.accent : .white.opacity(0.25),
                                                                       lineWidth: themeID == theme.id ? 3 : 1))
                                        .overlay(Image(systemName: "checkmark")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundStyle(.white)
                                            .shadow(radius: 1)
                                            .opacity(themeID == theme.id ? 1 : 0))
                                        .padding(.top, 2)
                                    Text(L(theme.name))
                                        .font(.caption2.weight(themeID == theme.id ? .semibold : .regular))
                                        .foregroundStyle(themeID == theme.id ? .primary : .secondary)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 6)
                }
                Picker(selection: $appearance) {
                    ForEach(AppAppearance.allCases) { a in
                        Text(L(a.name)).tag(a.rawValue)
                    }
                } label: {
                    Text(L("Appearance"))
                }
                .pickerStyle(.segmented)
            } header: {
                Label(L("Theme"), systemImage: "paintpalette")
            } footer: {
                Text(L("Accent color and light/dark override for ReGlass only."))
                    .font(.footnote)
            }
            .themedCard()

            Section {
                Toggle(isOn: $reassertWrites) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L("Re-assert tweak changes"))
                        Text(L("Writes preference tweaks several times so iOS can't revert them, and warns you if the system writes them back. Slower — turn on only if changes don't stick."))
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
            } header: {
                Label(L("Glass writes"), systemImage: "switch.2")
            }
            .themedCard()

            Section {
                Picker(selection: $language) {
                    ForEach(languages, id: \.code) { lang in
                        Text(lang.name).tag(lang.code)
                    }
                } label: {
                    Text(L("Language"))
                }
                .onChange(of: language) { _, newValue in
                    LocalizationManager.shared.setLanguage(newValue)
                    applyLanguage(newValue)
                }
            } header: {
                Label(L("Language"), systemImage: "globe")
            } footer: {
                Text(L("Choose the app language. Restart the app to apply."))
                    .font(.footnote)
            }
            .themedCard()

            Section {
                NavigationLink {
                    LicenseView()
                } label: {
                    Label(L("Licenses & Credits"), systemImage: "text.book.closed")
                }
                NavigationLink {
                    FeatureFlagsTool()
                } label: {
                    Label("FeatureFlags (SpringBoard)", systemImage: "switch.2")
                }
            }
            .themedCard()

            Section {
                Text(L("For learning and research. Rewriting system files is unofficial and may make SpringBoard behave unexpectedly. Originals are backed up first, but use at your own risk."))
                    .font(.footnote).foregroundStyle(.secondary)
            } footer: {
                VStack(spacing: 6) {
                    Text("\(Brand.name) \(Brand.version) (\(Brand.build))")
                    Text(Brand.osRange)
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .padding(.vertical, 6)
            }
            .themedCard()
        }
        .navigationTitle(L("Settings"))
        .themedScreenBackground(themeID)
        .alert(L("Access"), isPresented: Binding(
            get: { model.accessTestResult != nil || model.carrierError != nil },
            set: { if !$0 { model.accessTestResult = nil; model.carrierError = nil } }
        )) {
            Button(L("OK")) { model.accessTestResult = nil; model.carrierError = nil }
        } message: {
            Text(model.accessTestResult ?? model.carrierError ?? "")
        }
    }

    /// Also writes AppleLanguages so normal (non-LiveContainer) installs localize
    /// system-provided UI; the in-app strings are driven by LocalizationManager.
    private func applyLanguage(_ code: String) {
        if code.isEmpty {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([code], forKey: "AppleLanguages")
        }
    }
}

private struct CarrierFolderPicker: UIViewControllerRepresentable {
    let onPick: @MainActor (URL) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false)
        picker.allowsMultipleSelection = false
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ controller: UIDocumentPickerViewController, context: Context) {}

    @MainActor
    final class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: @MainActor (URL) -> Void
        private var completed = false

        init(onPick: @escaping @MainActor (URL) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            guard !completed, let url = urls.first else { return }
            completed = true
            onPick(url)
        }
    }
}
