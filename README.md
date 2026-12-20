# ReGlass

A Liquid Glass control panel for iPhone on iOS 26–27. No jailbreak: ReGlass
uses the hotd0g/blobswap sandbox escape to write the matching preference files,
with automatic backup and restore of the original values.

## What it does

- **Turn off & fallback** — disable Liquid Glass globally, force the Solarium
  fallback, or remove individual glass surfaces (dock, buttons, Lock Screen,
  clock, specular highlights, shadows…).
- **Glass effects** — extra Solarium, Calistoga, SwiftUI and UIKit switches.
- **Fine tuning** — blur radius, highlight strength, shadows, tint, stacked
  image depth/parallax, floating panel transforms and more.
- **Widgets** and **Debug & experimental** keys, collapsed by default.
- A live preview at the top of the screen (notification, action buttons and a
  floating tab bar) so you can see what Disable / Fallback change.
- Vietnamese and English UI (more languages fall back to English).

Every change is applied to the user-domain preference file and needs a
force-restart to take effect. ReGlass backs up each key it touches and can
restore the originals.

## Access

- Pick a folder under **On My iPhone** for the blobswap carrier, or import a
  sandbox token.
- If the **blobswap** app is installed with saved tokens, ReGlass imports them
  automatically at launch.

## Build

The checked-in sources are built as an unsigned IPA by GitHub Actions
(`.github/workflows/build.yml`) on a macOS runner using XcodeGen and
`xcodebuild`. There is no checked-in Xcode project; `project.yml` is the source
of truth.

## Credits & license

ReGlass is a derivative of [Samae](https://github.com/Mikasa-san/Samae)
(GPL-3.0) and includes Liquid Glass preference data ported from
[GoldenNugget-mobile](https://github.com/GoldensHQ/GoldenNugget-mobile)
(AGPL-3.0). The combined work is distributed under **AGPL-3.0**. Every upstream
author is credited in the app under **Settings → Licenses & Credits**; the ported
key list is documented in [GOLDENNUGGET_PORT.md](GOLDENNUGGET_PORT.md).
