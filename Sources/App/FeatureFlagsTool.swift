// SPDX-License-Identifier: GPL-3.0-only
//
//  FeatureFlagsTool.swift
//  Read the system SpringBoard feature-flag plist (plain system read) and the
//  on-device override (needs a hotd0g grant), edit the override and write it
//  back. Overrides are cached at boot: reboot after writing.
//

import SwiftUI

struct FeatureFlagsTool: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @State private var overrideText = ""
    @State private var systemText = ""
    @State private var status = ""
    @State private var busy = false

    private static let overridePath = "/private/var/preferences/FeatureFlags/Domain/SpringBoard.plist"
    private static let systemPath = "/System/Library/FeatureFlags/Domain/SpringBoard.plist"

    var body: some View {
        List {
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

            Section {
                Text(systemText.isEmpty ? "Chưa đọc." : systemText)
                    .font(.system(size: 10, design: .monospaced))
                    .textSelection(.enabled)
            } header: {
                Text("Bản gốc hệ thống")
            }
            .themedCard()
        }
        .navigationTitle("FeatureFlags")
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if busy { ProgressView() }
            }
        }
    }

    // MARK: - Read

    private func readSystem() {
        let text = Self.render(try? Data(contentsOf: URL(fileURLWithPath: Self.systemPath)))
        if let text {
            systemText = text
            status = "Đọc bản gốc: OK (\(text.count) ký tự)"
        } else {
            status = "Không đọc được \(Self.systemPath)"
        }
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
                text = Self.render(data)
                message = text == nil
                    ? "File tồn tại nhưng không phải plist hợp lệ (\(data.count) bytes)"
                    : "Đọc override: OK (\(data.count) bytes)"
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
                // Validate before touching the file.
                _ = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
                try Hotd0g.grant("/private/var/preferences")
                let url = URL(fileURLWithPath: Self.overridePath)
                let binary = try PropertyListSerialization.data(fromPropertyList:
                    PropertyListSerialization.propertyList(from: data, options: [], format: nil),
                    format: .binary, options: 0)
                try binary.write(to: url)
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

    /// Pretty XML for a plist, or nil when the data is not a plist.
    private static func render(_ data: Data?) -> String? {
        guard let data,
              let object = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
              let xml = try? PropertyListSerialization.data(fromPropertyList: object, format: .xml, options: 0),
              let text = String(data: xml, encoding: .utf8)
        else { return nil }
        return text
    }
}
