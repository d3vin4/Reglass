// SPDX-License-Identifier: GPL-3.0-only
//
//  FeatureFlagsTool.swift
//  Browse the system SpringBoard feature-flag plist, add overrides and write
//  the override file back. Overrides are cached at boot: reboot after writing.
//

import SwiftUI

struct FeatureFlagsTool: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @State private var overrideText = ""
    @State private var systemFlags: [String: Any] = [:]
    @State private var query = ""
    @State private var newFlag = ""
    @State private var phase = "FeatureComplete"
    @State private var status = ""
    @State private var busy = false

    private static let overridePath = "/private/var/preferences/FeatureFlags/Domain/SpringBoard.plist"
    private static let systemPath = "/System/Library/FeatureFlags/Domain/SpringBoard.plist"

    private var filteredFlags: [String] {
        let keys = systemFlags.keys.sorted()
        guard !query.isEmpty else { return keys }
        return keys.filter { $0.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        List {
            readSection
            presetSection
            addSection
            systemSection
            overrideSection
        }
        .navigationTitle("FeatureFlags")
        .navigationBarTitleDisplayMode(.inline)
        .searchable(text: $query, prompt: "Tìm flag hệ thống")
        .themedScreenBackground(themeID)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if busy { ProgressView() }
            }
        }
    }

    // MARK: - Sections

    private var readSection: some View {
        Section {
            Button {
                readSystem()
            } label: {
                Label("Đọc bản gốc hệ thống", systemImage: "internaldrive")
            }
            Button {
                readOverride()
            } label: {
                Label("Đọc override trên máy", systemImage: "iphone")
            }
            if !status.isEmpty {
                Text(status).font(.caption).foregroundStyle(.secondary)
            }
        } header: {
            Text("Đọc")
        } footer: {
            Text("Bản gốc nằm trong /System và đọc trực tiếp được. Override nằm trong /private/var/preferences nên cần hotd0g grant.")
                .font(.footnote)
        }
        .themedCard()
    }

    private var presetSection: some View {
        Section {
            Button {
                addFlags(["CornerPocket", "CoverSheetSpotlightPullDown"], phase: "FeatureComplete")
            } label: {
                Label("Thêm CornerPocket + Spotlight", systemImage: "bolt.fill")
            }
        } header: {
            Text("Preset")
        } footer: {
            Text("Thêm vào override với DevelopmentPhase = FeatureComplete và Enabled = true.")
                .font(.footnote)
        }
        .themedCard()
    }

    private var addSection: some View {
        Section {
            HStack(spacing: 8) {
                TextField("Tên flag", text: $newFlag)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .font(.caption.monospaced())
                Picker("Phase", selection: $phase) {
                    Text("FeatureComplete").tag("FeatureComplete")
                    Text("Development").tag("Development")
                }
                .labelsHidden()
                .pickerStyle(.menu)
                Button {
                    addFlags([newFlag], phase: phase)
                    newFlag = ""
                } label: {
                    Image(systemName: "plus.circle.fill")
                }
                .disabled(newFlag.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        } header: {
            Text("Thêm flag")
        }
        .themedCard()
    }

    private var systemSection: some View {
        Section {
            if systemFlags.isEmpty {
                Text("Bấm Đọc bản gốc để nạp danh sách.").foregroundStyle(.secondary)
            }
            ForEach(filteredFlags, id: \.self) { name in
                Button {
                    addFlags([name], phase: "FeatureComplete")
                } label: {
                    HStack {
                        Text(name).font(.subheadline)
                        Spacer(minLength: 0)
                        Text(phaseOf(name))
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Image(systemName: "plus.circle").foregroundStyle(Color.accentColor)
                    }
                }
                .buttonStyle(.plain)
            }
        } header: {
            Text("Flag hệ thống (\(systemFlags.count))")
        } footer: {
            if !systemFlags.isEmpty {
                Text("Bấm một flag để thêm override FeatureComplete.")
                    .font(.footnote)
            }
        }
        .themedCard()
    }

    private var overrideSection: some View {
        Section {
            TextEditor(text: $overrideText)
                .font(.system(size: 11, design: .monospaced))
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .frame(minHeight: 220)
            Button(role: .destructive) {
                writeOverride()
            } label: {
                Label("Ghi override", systemImage: "square.and.arrow.down")
            }
            .disabled(busy || overrideText.isEmpty)
        } header: {
            Text("Override")
        } footer: {
            Text("Ghi đè toàn bộ file. Reboot sau khi ghi vì FeatureFlags được cache lúc boot.")
                .font(.footnote)
        }
        .themedCard()
    }

    // MARK: - Read

    private func readSystem() {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: Self.systemPath)),
              let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let dict = object as? [String: Any] else {
            status = "Không đọc được \(Self.systemPath)"
            return
        }
        systemFlags = dict
        status = "Đọc bản gốc: \(dict.count) flag"
    }

    private func readOverride() {
        guard !busy else { return }
        busy = true
        status = "Đang đọc override…"
        Task.detached {
            var message = ""
            var text: String?
            do {
                try Hotd0g.grant("/private/var/preferences")
                let data = try Data(contentsOf: URL(fileURLWithPath: Self.overridePath))
                if let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
                   let xml = try? PropertyListSerialization.data(fromPropertyList: object, format: .xml, options: 0),
                   let rendered = String(data: xml, encoding: .utf8) {
                    text = rendered
                    message = "Đọc override: OK (\(data.count) bytes)"
                } else {
                    message = "File tồn tại nhưng không phải plist hợp lệ (\(data.count) bytes)"
                }
            } catch {
                message = "Không đọc được: \(error.localizedDescription)"
            }
            await MainActor.run {
                if let text { overrideText = text }
                status = message
                busy = false
            }
        }
    }

    // MARK: - Write

    private func writeOverride() {
        guard !busy else { return }
        busy = true
        status = "Đang ghi…"
        let text = overrideText
        Task.detached {
            var message = ""
            do {
                guard let data = text.data(using: .utf8) else {
                    throw CocoaError(.fileWriteInapplicableStringEncoding)
                }
                let object = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                let binary = try PropertyListSerialization.data(fromPropertyList: object, format: .binary, options: 0)
                try Hotd0g.grant("/private/var/preferences")
                try binary.write(to: URL(fileURLWithPath: Self.overridePath))
                message = "Đã ghi \(binary.count) bytes. Reboot để áp dụng."
            } catch {
                message = "Ghi lỗi: \(error.localizedDescription)"
            }
            await MainActor.run {
                status = message
                busy = false
            }
        }
    }

    // MARK: - Helpers

    private func parse(_ text: String) -> [String: Any] {
        guard let data = text.data(using: .utf8),
              let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let dict = object as? [String: Any] else { return [:] }
        return dict
    }

    private func render(_ dict: [String: Any]) -> String? {
        guard let data = try? PropertyListSerialization.data(fromPropertyList: dict, format: .xml, options: 0)
        else { return nil }
        return String(data: data, encoding: .utf8)
    }

    private func addFlags(_ names: [String], phase: String) {
        var dict = parse(overrideText)
        for raw in names {
            let name = raw.trimmingCharacters(in: .whitespaces)
            guard !name.isEmpty else { continue }
            dict[name] = ["Enabled": true, "DevelopmentPhase": phase]
        }
        if let text = render(dict) {
            overrideText = text
            status = "Đã thêm \(names.count) flag vào override"
        }
    }

    private func phaseOf(_ name: String) -> String {
        guard let row = systemFlags[name] as? [String: Any] else { return "" }
        if let phase = row["DevelopmentPhase"] as? String { return phase }
        if let enabled = row["Enabled"] as? Bool { return enabled ? "Enabled" : "Disabled" }
        return ""
    }
}
