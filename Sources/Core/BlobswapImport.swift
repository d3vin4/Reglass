// SPDX-License-Identifier: GPL-3.0-only
//
//  BlobswapImport.swift
//  If a blobswap/hotd0g helper is installed with saved sandbox tokens, import
//  them into Hotd0g's token store on launch.
//
//  The helper's bundle identifier is not fixed: it is re-signed with whatever
//  certificate the user owns ("change the helper's Bundle ID to match your
//  provisioning profile"), so it is found by looking for its saved token keys
//  in each app's Preferences plist instead of by bundle id.
//

import Foundation

enum BlobswapImport {
    /// Keys blobswap writes to its own UserDefaults.
    private static let tokenKeys = ["token", "library_token"]

    /// Scans installed app containers for saved blobswap tokens and feeds them
    /// to Hotd0g. Returns the paths that became reachable. Call off the main
    /// thread: container access and token consumption both go through XPC.
    @discardableResult
    static func importIfInstalled(log: (String) -> Void = { _ in }) -> [String] {
        let fm = FileManager.default
        var raw: [String] = []
        var seen = Set<String>()

        for container in ContainerLookup.allDataContainers() {
            try? Hotd0g.grant(container)
            let prefsDir = container + "/Library/Preferences"
            guard let files = try? fm.contentsOfDirectory(atPath: prefsDir) else { continue }
            for file in files where file.hasSuffix(".plist") {
                let path = prefsDir + "/" + file
                guard let data = (try? Hotd0g.readOptional(path)) ?? nil,
                      let dict = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
                else { continue }
                for key in tokenKeys {
                    guard let token = dict[key] as? String else { continue }
                    let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty, seen.insert(trimmed).inserted {
                        raw.append(trimmed)
                    }
                }
            }
        }

        guard !raw.isEmpty else {
            return []
        }
        let result = Hotd0g.importTokens(raw.joined(separator: "\n"))
        log("[blobswap] found \(raw.count) token(s), imported \(result.consumed) · \(result.paths.joined(separator: ", "))")
        return result.paths
    }
}
