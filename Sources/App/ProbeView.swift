// SPDX-License-Identifier: GPL-3.0-only
//
//  ProbeView.swift
//  Read-only probe: access flags, per-domain readability and the Liquid Glass
//  values actually present on disk, with a shareable text report.
//

import SwiftUI
import UIKit

struct ProbeView: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"
    @ObservedObject private var log = SamaeLog.shared
    @State private var report = ""
    @State private var domainRows: [DomainProbe] = []
    @State private var glassRows: [GlassProbe] = []
    @State private var busy = true

    struct DomainProbe: Identifiable {
        let id: String
        let file: String
        let keys: Int
        let exists: Bool
    }

    struct GlassProbe: Identifiable {
        let id: String
        let title: String
        let domain: String
        let value: String
    }

    var body: some View {
        List {
            Section {
                LabeledContent(L("Access"), value: PlistStore.shared.accessMethod)
                LabeledContent("hotd0g", value: hotd0gSummary)
                if let group = Hotd0g.appGroupIdentifier {
                    LabeledContent(L("App group"), value: group)
                }
            } header: {
                Label(L("Access"), systemImage: "lock.open")
            }
            .themedCard()

            Section {
                ForEach(domainRows) { row in
                    HStack {
                        Text(row.file).font(.caption.monospaced())
                        Spacer()
                        Text(row.exists ? "\(row.keys) " + L("keys") : L("not readable"))
                            .font(.caption)
                            .foregroundStyle(row.exists ? Color.secondary : Color.orange)
                    }
                }
            } header: {
                Label(L("Preference domains"), systemImage: "doc.text")
            } footer: {
                Text(L("Read-only check of the files the Liquid Glass keys live in."))
                    .font(.footnote)
            }
            .themedCard()

            Section {
                if glassRows.isEmpty {
                    Text(L("No Liquid Glass key is set on this device.")).foregroundStyle(.secondary)
                }
                ForEach(glassRows) { row in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(L(row.title))
                        Text("\(row.domain) · \(row.id) = \(row.value)")
                            .font(.caption.monospaced())
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Label(L("Liquid Glass keys set"), systemImage: "drop")
            } footer: {
                Text(L("Only keys present on disk are listed. Use Apply in the Liquid Glass tool to change them."))
                    .font(.footnote)
            }
            .themedCard()

            Section {
                if log.lines.isEmpty {
                    Text(L("No activity yet.")).foregroundStyle(.secondary)
                } else {
                    Text(log.lines.suffix(8).joined(separator: "\n"))
                        .font(.system(.caption2, design: .monospaced))
                        .textSelection(.enabled)
                        .lineLimit(12)
                }
            } header: {
                Label(L("Recent activity"), systemImage: "text.alignleft")
            }
            .themedCard()
        }
        .navigationTitle(L("Probe"))
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: report) {
                    Image(systemName: "square.and.arrow.up")
                }
                .disabled(report.isEmpty)
                .accessibilityLabel(L("Share Probe"))
            }
        }
        .overlay { if busy { ProgressView() } }
        .task { await run() }
    }

    private var hotd0gSummary: String {
        "unsandboxed \(Hotd0g.isUnsandboxed ? "yes" : "no") · token \(Hotd0g.hasBroadToken ? "yes" : "no") · carrier \(Hotd0g.hasCarrier ? "yes" : "no") · fpid \(Hotd0g.carrierHasFpid ? "yes" : "no")"
    }

    private func run() async {
        guard report.isEmpty else { return }
        busy = true
        let tweaks = SBCatalog.liquidGlassTweaks
        let domains = Set(tweaks.map(\.domain))
        let result = await Task.detached { () -> ([DomainProbe], [GlassProbe]) in
            let store = PlistStore.shared
            var dictionaries: [PlistDomain: [String: Any]] = [:]
            var domainProbes: [DomainProbe] = []
            for domain in PlistDomain.allCases where domains.contains(domain) {
                let dict = store.dictionary(for: domain)
                dictionaries[domain] = dict
                let path = "/private/var/mobile/Library/Preferences/" + domain.fileName
                domainProbes.append(DomainProbe(id: domain.rawValue, file: domain.fileName,
                                                keys: dict.count,
                                                exists: FileManager.default.fileExists(atPath: path)))
            }
            var glassProbes: [GlassProbe] = []
            for tweak in tweaks {
                guard let value = dictionaries[tweak.domain]?[tweak.key] else { continue }
                glassProbes.append(GlassProbe(id: tweak.key, title: tweak.titleKey,
                                              domain: tweak.domain.fileName, value: "\(value)"))
            }
            return (domainProbes, glassProbes)
        }.value
        domainRows = result.0
        glassRows = result.1
        report = makeReport(domains: result.0, glass: result.1, tweaks: tweaks)
        busy = false
    }

    private func makeReport(domains: [DomainProbe], glass: [GlassProbe], tweaks: [SBTweak]) -> String {
        var lines: [String] = []
        lines.append("Samae probe report")
        lines.append("Generated: \(ISO8601DateFormatter().string(from: .now))")
        lines.append("App: \(Brand.name) \(Brand.version) (\(Brand.build)) · com.hitori.samae")
        lines.append("OS: \(UIDevice.current.model) · \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)")
        lines.append("Supported: \(Brand.osRange)")
        lines.append("Access: \(PlistStore.shared.accessMethod)")
        lines.append("hotd0g: \(hotd0gSummary)")
        if let group = Hotd0g.appGroupIdentifier {
            lines.append("App group: \(group)")
        }
        lines.append("")
        lines.append("Preference domains:")
        for row in domains {
            lines.append("  \(row.file): \(row.exists ? "\(row.keys) keys" : "not readable")")
        }
        lines.append("")
        lines.append("Liquid Glass keys present: \(glass.count)/\(tweaks.count)")
        for row in glass.sorted(by: { $0.id < $1.id }) {
            lines.append("  \(row.domain) · \(row.id) = \(row.value)")
        }
        lines.append("")
        lines.append("Session log (tail):")
        lines.append(contentsOf: log.lines.suffix(40))
        return lines.joined(separator: "\n")
    }
}
