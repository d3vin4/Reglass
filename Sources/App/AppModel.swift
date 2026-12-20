// SPDX-License-Identifier: GPL-3.0-only
//
//  AppModel.swift
//  Access state for ReGlass: carrier/blobswap, MCM token and respring.
//

import Foundation
import SwiftUI
import UIKit

final class LineCollector: @unchecked Sendable {
    private let lock = NSLock()
    private var lines: [String] = []
    private let tag: String

    init(tag: String = "reglass") { self.tag = tag }

    func add(_ line: String) {
        lock.lock(); lines.append(line); lock.unlock()
        NSLog("[ReGlass] %@", line)
        SamaeLog.shared.append("[\(tag)] \(line)")
    }

    var snapshot: [String] {
        lock.lock(); defer { lock.unlock() }
        return lines
    }
}

@MainActor
final class AppModel: ObservableObject {
    @Published var alertMessage: String?
    @Published var busy = false
    @Published var busyTitle = ""
    @Published var isRespringing = false
    /// True when no carrier folder has been chosen yet (blobswap route).
    @Published var needsCarrier = false
    @Published var carrierPath: String?
    @Published var accessTestResult: String?
    @Published var carrierError: String?

    /// Present the WebKit-based NeoSpring respring.
    func respring() {
        guard !isRespringing else { return }
        SamaeLog.shared.append("[springboard] respring requested (NeoSpring)")
        isRespringing = true
    }

    var accessMethod: String { PlistStore.shared.accessMethod }
    var hasCarrier: Bool { carrierPath != nil }
    /// Whether file access actually works now — a carrier, an imported token, or
    /// an unsandboxed build all count.
    var accessReady: Bool {
        carrierPath != nil || Hotd0g.isUnsandboxed || Hotd0g.hasBroadToken || Hotd0g.carrierHasFpid
    }
    var carrierDetail: String {
        if Hotd0g.isUnsandboxed { return L("Full access — no sandbox") }
        if Hotd0g.hasBroadToken { return L("Connected via sandbox token") }
        if let carrierPath { return carrierPath }
        if Hotd0g.carrierHasFpid { return L("Connected automatically") }
        if MCMExploit.isActive { return L("MCM token active for MobileGestalt only") }
        return L("Pick any folder under On My iPhone")
    }

    func bootstrap() async {
        Hotd0g.installLogger()
        SamaeLog.shared.append("[app] \(Brand.name) \(Brand.version) (\(Brand.build)) · iOS \(UIDevice.current.systemVersion) · \(UIDevice.current.model)")
        // MCM class-7 escape: mint a process-wide token for the MobileGestalt
        // cache before the blobswap carrier is needed. Tokens die with the
        // process, so this runs on every launch.
        let mcmToken = await Task.detached(priority: .userInitiated) {
            MCMExploit.acquireAutoToken()
        }.value
        SamaeLog.shared.append("[access] MCM class-7: \(MCMExploit.statusDetail)")
        if mcmToken {
            SamaeLog.shared.append("[access] MCM token active for \(MCMExploit.defaultTarget)")
        }
        carrierPath = Hotd0g.restoreCarrier()
        if carrierPath == nil {
            let found = await Task.detached { Hotd0g.autoDiscoverCarrier() }.value
            if found, Hotd0g.carrierHasFpid {
                carrierPath = Hotd0g.restoreCarrier() ?? L("Automatic (On My iPhone)")
            }
        }
        needsCarrier = carrierPath == nil && !Hotd0g.isUnsandboxed && !Hotd0g.hasBroadToken
        SamaeLog.shared.append("[access] carrier status: \(Hotd0g.carrierStatus())")
        if let carrierPath {
            SamaeLog.shared.append("[access] carrier folder: \(carrierPath)")
        } else {
            SamaeLog.shared.append("[access] no carrier folder yet; choose one under On My iPhone")
        }
        // If blobswap is installed with saved sandbox tokens, consume them so
        // its grants are available in this process too.
        let imported = await Task.detached(priority: .userInitiated) {
            BlobswapImport.importIfInstalled()
        }.value
        if !imported.isEmpty {
            SamaeLog.shared.append("[access] auto-imported blobswap tokens: \(imported.joined(separator: ", "))")
        }
    }

    /// Persists the folder the user picked under "On My iPhone" and activates
    /// blobswap's carrier route for every later grant.
    func setCarrier(_ url: URL) {
        do {
            carrierPath = try Hotd0g.saveCarrier(url)
            needsCarrier = false
            carrierError = nil
            SamaeLog.shared.append("[access] carrier folder: \(carrierPath ?? "?")")
            SamaeLog.shared.append("[access] carrier status: \(Hotd0g.carrierStatus())")
        } catch {
            needsCarrier = true
            carrierError = L("The carrier folder could not be saved: ") + error.localizedDescription
            SamaeLog.shared.append("[access] carrier failed: \(error.localizedDescription)")
        }
    }

    /// Grants a few representative paths and reports each stage. Runs off the
    /// main thread because the shim blocks on XPC replies.
    func testAccess() {
        let osVersion = UIDevice.current.systemVersion
        let deviceModel = UIDevice.current.model
        Task.detached(priority: .userInitiated) {
            func badge(_ ok: Bool) -> String { ok ? "\u{2705}" : "\u{274C}" }
            var sections: [String] = []

            sections.append("\u{1F4F1} " + L("App"))
            sections.append("   " + (Bundle.main.bundleIdentifier ?? "?"))
            sections.append("   iOS " + osVersion + " · " + deviceModel)

            let carrier = Hotd0g.carrierStatus()
            let carrierSet = (carrier["set"] as? NSNumber)?.boolValue ?? false
            let hasFpid = Hotd0g.carrierHasFpid
            sections.append("")
            sections.append("\u{1F4C1} " + L("Carrier (blobswap)"))
            sections.append("   " + badge(carrierSet) + " " + L("Bookmark saved"))
            sections.append("   " + badge(hasFpid) + " " + L("FileProvider identifier present"))

            let mcmActive = MCMExploit.isActive
            let mcmDetail = MCMExploit.statusDetail
            sections.append("")
            sections.append("\u{1F511} " + L("MCM class-7 token"))
            sections.append("   " + badge(mcmActive) + " " + L("Token minted and consumed"))
            if !mcmDetail.isEmpty { sections.append("   " + mcmDetail) }

            let hasGroup = Hotd0g.hasAppGroup
            let groupID = Hotd0g.appGroupIdentifier ?? "-"
            sections.append("")
            sections.append("\u{1F4E6} " + L("App Group"))
            sections.append("   " + badge(hasGroup) + " " + groupID)

            let connected = Hotd0g.connect()
            sections.append("")
            sections.append("\u{1F517} " + L("XPC connect"))
            sections.append("   " + badge(connected) + " " + (connected ? L("Ready") : L("Refused")))

            sections.append("")
            sections.append("\u{1F4C2} " + L("Representative paths"))
            for path in ["/private/var/mobile/Library",
                         "/private/var/mobile/Library/FrontBoard",
                         "/private/var/mobile/Containers/Data/Application"] {
                let short = (path as NSString).lastPathComponent
                do {
                    try Hotd0g.grant(path)
                    let readable = FileManager.default.isReadableFile(atPath: path)
                    sections.append("   " + badge(readable) + " " + short + "  (" + path + ")")
                } catch {
                    sections.append("   \u{274C} " + short + "  \u{2014}  " + error.localizedDescription)
                }
            }

            let text = sections.joined(separator: "\n")
            NSLog("[ReGlass] access-test\n%@", text)
            await MainActor.run { self.accessTestResult = text }
        }
    }
}
