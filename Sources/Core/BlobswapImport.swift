// SPDX-License-Identifier: GPL-3.0-only
//
//  BlobswapImport.swift
//  If the blobswap app is installed and has saved sandbox tokens, import them
//  into Hotd0g's token store on launch.
//

import Foundation

enum BlobswapImport {
    static let bundleID = "com.roooot.blobswap"

    /// blobswap keeps its tokens in its own standard UserDefaults under
    /// "token" and "library_token". Reads that preferences plist from its data
    /// container and feeds the tokens to Hotd0g. Returns the paths that became
    /// reachable. Call off the main thread: container lookup and token
    /// consumption both go through XPC.
    @discardableResult
    static func importIfInstalled(log: (String) -> Void = { _ in }) -> [String] {
        guard let container = ContainerLookup.dataContainer(forApp: bundleID) else {
            return []
        }
        let prefs = container + "/Library/Preferences/\(bundleID).plist"
        guard let data = (try? Hotd0g.readOptional(prefs)) ?? nil,
              let dict = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) as? [String: Any]
        else {
            log("[blobswap] installed, but its preferences could not be read")
            return []
        }
        let tokens = ["token", "library_token"]
            .compactMap { dict[$0] as? String }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        guard !tokens.isEmpty else {
            log("[blobswap] installed, no saved tokens")
            return []
        }
        let result = Hotd0g.importTokens(tokens.joined(separator: "\n"))
        log("[blobswap] found \(tokens.count) token(s), imported \(result.consumed) · \(result.paths.joined(separator: ", "))")
        return result.paths
    }
}
