// SPDX-License-Identifier: GPL-3.0-only
//
//  ContainerLookup.swift
//  Resolve app data containers by bundle identifier. All reads go through
//  Hotd0g; callers get absolute paths they can grant and read.
//

import Foundation
import Darwin

enum ContainerLookup {
    static let dataRoot = "/private/var/mobile/Containers/Data/Application"

    // MARK: - Identity

    /// The identifier a container records for itself. Reads the metadata plist,
    /// then the containermanager identity xattr, then any reverse-DNS token in
    /// the xattr blob. The container must have been granted first.
    static func identity(of container: String) -> String? {
        let meta = container + "/.com.apple.mobile_container_manager.metadata.plist"
        if let data = try? Hotd0g.readOptional(meta),
           let d = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
           let bid = d["MCMMetadataIdentifier"] as? String, bid.contains(".") {
            return bid
        }
        let attr = "com.apple.containermanager.identity"
        let len = getxattr(container, attr, nil, 0, 0, 0)
        guard len > 0 else { return nil }
        var buf = [UInt8](repeating: 0, count: len)
        guard getxattr(container, attr, &buf, len, 0, 0) == len else { return nil }
        let data = Data(buf)
        if let d = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any],
           let bid = d["MCMMetadataIdentifier"] as? String, bid.contains(".") {
            return bid
        }
        if let text = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .ascii) {
            return firstReverseDNS(in: text)
        }
        return nil
    }

    /// First reverse-DNS identifier in a blob, skipping the container-manager's
    /// own keys, so the xattr's embedded app id is what comes back.
    static func firstReverseDNS(in text: String) -> String? {
        guard let re = try? NSRegularExpression(
            pattern: "[A-Za-z][A-Za-z0-9-]*(?:[.][A-Za-z0-9_-]+)+") else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        for m in re.matches(in: text, options: [], range: range) {
            guard let r = Range(m.range, in: text) else { continue }
            let tok = String(text[r])
            if tok.hasPrefix("com.apple.containermanager") || tok.contains("mobile_container") { continue }
            return tok
        }
        return nil
    }

    // MARK: - Forward lookups

    /// The data container for an app, or nil. Grants the Containers parent
    /// once, then the root and each child, and matches the container identity
    /// or the app's own Preferences plist.
    static func dataContainer(forApp bundleID: String) -> String? {
        try? Hotd0g.grant("/private/var/mobile/Containers")
        try? Hotd0g.grant(dataRoot)
        let fm = FileManager.default
        guard let uuids = try? fm.contentsOfDirectory(atPath: dataRoot) else { return nil }
        for uuid in uuids {
            let container = dataRoot + "/" + uuid
            try? Hotd0g.grant(container)
            if let id = identity(of: container), id.caseInsensitiveCompare(bundleID) == .orderedSame {
                return container
            }
            var st = stat()
            if lstat(container + "/Library/Preferences/\(bundleID).plist", &st) == 0 {
                return container
            }
        }
        return nil
    }

    /// Every app data container, with the Containers parent and the data root
    /// granted. Children are not granted individually; callers that read one
    /// container should grant it first.
    static func allDataContainers() -> [String] {
        try? Hotd0g.grant("/private/var/mobile/Containers")
        try? Hotd0g.grant(dataRoot)
        guard let uuids = try? FileManager.default.contentsOfDirectory(atPath: dataRoot) else { return [] }
        return uuids.map { dataRoot + "/" + $0 }
    }
}
