// SPDX-License-Identifier: GPL-3.0-only
//
//  CardFaceApp.swift
//  ReGlass app entry.
//

import SwiftUI
import UIKit
import UniformTypeIdentifiers

@main
struct ReGlassApp: App {
    @StateObject private var model = AppModel()
    @StateObject private var springboard = SpringBoardModel()
    @StateObject private var localization = LocalizationManager.shared

    init() {
        // First-launch defaults: a lavender glass look at 20% card opacity.
        UserDefaults.standard.register(defaults: [
            AppThemeStore.key: "glassLavender",
            ThemeStyle.cardOpacityKey: 0.2,
        ])
        Hotd0g.consumeSavedTokens()
        UIDocumentPickerViewController.samaeInstallFolderPickerFix()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(model)
                .environmentObject(springboard)
                .environment(\.locale, localization.code.isEmpty
                             ? Locale.autoupdatingCurrent
                             : Locale(identifier: localization.code))
                .id(localization.code)
        }
    }
}

extension UIDocumentPickerViewController {
    /// On newer iOS the system can force `asCopy = true` on a folder picker,
    /// which returns a URL whose bookmark lacks the FileProvider identifier the
    /// carrier folder needs — so Hotd0g.saveCarrier rejects an otherwise valid
    /// folder. Swizzle the initializer so folder pickers always open in place.
    static func samaeInstallFolderPickerFix() {
        guard let original = class_getInstanceMethod(
                self, #selector(UIDocumentPickerViewController.init(forOpeningContentTypes:asCopy:))),
              let replacement = class_getInstanceMethod(
                self, #selector(UIDocumentPickerViewController.samae_init(forOpeningContentTypes:asCopy:)))
        else { return }
        method_exchangeImplementations(original, replacement)
    }

    @objc func samae_init(forOpeningContentTypes contentTypes: [UTType], asCopy: Bool) -> UIDocumentPickerViewController {
        let copy = contentTypes.contains(.folder) ? false : asCopy
        return samae_init(forOpeningContentTypes: contentTypes, asCopy: copy)
    }
}
