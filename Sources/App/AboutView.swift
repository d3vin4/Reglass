// SPDX-License-Identifier: GPL-3.0-only
//
//  AboutView.swift
//  Licenses & credits. Every upstream author is credited here.
//

import SwiftUI

struct LicenseView: View {
    @AppStorage(AppThemeStore.key) private var themeID = "default"

    private struct Credit: Identifiable {
        let id = UUID()
        let name: String
        let author: String
        let license: String
        let url: String
    }

    private let credits: [Credit] = [
        .init(name: "Samae", author: "Mikasa-san", license: "GPL-3.0",
              url: "https://github.com/Mikasa-san/Samae"),
        .init(name: "hotd0g", author: "Simon Münch (lostfnm)", license: "GPL-3.0",
              url: "https://github.com/lostfnm/hotd0g"),
        .init(name: "blobswap", author: "roooot (ruter)", license: "GPL-3.0",
              url: "https://github.com/rooootdev/blobswap"),
        .init(name: "NeoSpring", author: "rooootdev · neonmodder123 · skadz108", license: "GPL-3.0",
              url: "https://github.com/rooootdev/neospring"),
        .init(name: "Ketamine", author: "Nouvborne", license: "GPL-3.0",
              url: "https://github.com/Nouvborne/Ketamine"),
        .init(name: "AirBeep", author: "LinkPass888", license: "GPL-3.0",
              url: "https://github.com/LinkPass888/AirBeep"),
        .init(name: "Nugget", author: "leminlimez", license: "GPL-3.0",
              url: "https://github.com/leminlimez/Nugget"),
        .init(name: "GoldenNugget-mobile", author: "GoldensHQ", license: "AGPL-3.0",
              url: "https://github.com/GoldensHQ/GoldenNugget-mobile"),
        .init(name: "WCLab", author: "huami1314", license: "GPL-3.0",
              url: "https://github.com/huami1314/WCLab"),
        .init(name: "AirCard-iOS", author: "Johnny Franks", license: "MIT",
              url: "https://github.com/Mak5er/AirCard-iOS"),
        .init(name: "AirliftSilence", author: "YiHoooong", license: "MIT",
              url: "https://github.com/YiHoooong/AirliftSilence"),
    ]

    var body: some View {
        List {
            Section(L("License")) {
                Text("GNU AGPL v3")
                Text(L("ReGlass is a derivative of Samae (GPL-3.0) and includes Liquid Glass preference data from GoldenNugget-mobile (AGPL-3.0), so the combined work is distributed under AGPL-3.0. Source is available in the repository above."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .themedCard()

            Section(L("Credits")) {
                ForEach(credits) { credit in
                    Link(destination: URL(string: credit.url)!) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(credit.name).foregroundStyle(.primary)
                                Text(credit.author).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            Text(credit.license).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .themedCard()

            Section {
                Text(L("NeoSpring respring is a WebKit-based technique. It is not a jailbreak and does not modify system binaries."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .themedCard()
        }
        .navigationTitle(L("Licenses & Credits"))
        .navigationBarTitleDisplayMode(.inline)
        .themedScreenBackground(themeID)
    }
}
