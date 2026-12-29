<!-- Copyright (c) 2026 AeroSpaceBar by Ronen Druker. -->

# YabaiBar

A macOS menu bar companion for [yabai](https://github.com/asmvik/yabai). See the Spaces and windows on each display, click to focus them, or hold Fn to hide the bar temporarily.

> **YabaiBar is an independent fork of [AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar), originally created by [Ronen Druker](https://github.com/rdrkr).**
>
> [Jakub Kubiak](https://github.com/Coderbeep) adapted the app for [yabai](https://github.com/asmvik/yabai) and maintains this fork independently. YabaiBar is unaffiliated with the original project and does not imply its endorsement.

## What changed

The fork replaces AeroSpace workspaces with native macOS Spaces. It tracks focus and fullscreen visibility per display and keeps the original menu bar group and wallpaper styling. Configuration lives in a TOML file. The in-app settings editor, license activation and automatic updater have been removed.

## Getting started

Use macOS 15.6 or later and full Xcode with Swift 6.2 or later. Start yabai and grant it Accessibility permission. For multiple displays, enable “Displays have separate Spaces” in System Settings.

```sh
./Scripts/build.sh -c Debug
open build/Build/Products/Debug/YabaiBar.app
```

The build script defaults to Release. Add `--clean` to rebuild from scratch. In Xcode, open `YabaiBar.xcodeproj` and select the `YabaiBar` scheme. Both configurations produce `YabaiBar.app`.

## Configuration

Edit `~/.config/yabaibar/yabaibar.toml` to change the appearance. The bar reloads supported values when the file changes. The app menu offers About and Quit. Older files using `aerospace-path` in `[general]` are still accepted. The current key is `yabai-path`.

YabaiBar listens to labeled yabai signals and checks the current state every ten seconds to recover from missed events. Workspace data stays on your Mac.

## Development

Run `./Scripts/test.sh` to test the three Swift packages. Run formatting and lint checks separately from builds. The view models use gateway protocols defined in Domain. For example, clicking a Space calls `SpacesGateway.focusSpace`. The app supplies `YabaiRepository`, which sends the command to yabai and publishes refreshed Space and window data. Tests supply a mock gateway so they can check focus requests without switching your desktop.

- `YabaiBar/` contains the app entry point, bundle metadata and artwork.
- `Packages/Domain/` defines Spaces, windows, groups and appearance.
- `Packages/Data/` handles yabai events, configuration, menu-bar capture and icon caching.
- `Packages/Presentation/` renders the panels and views for each display.

## Credits and license

AeroSpaceBar © 2025–2026 Ronen Druker. YabaiBar modifications © 2026 Jakub Kubiak.

YabaiBar is free software. You may modify and redistribute it under the [GNU Affero General Public License, version 3](LICENSE). It comes without warranty, to the extent permitted by law.

The complete license is also available in **About YabaiBar**.

### Fork history

- **22 August 2026** — Jakub Kubiak added real-time focus updates and changed workspace styling in [his AeroSpaceBar fork](https://github.com/Coderbeep/AeroSpaceBar/commit/271509f6c7ae2838278dfbcdd9ab4c1b4ac2d1f9).
- **29 December 2026** — The tag `local-yabaibar-import` records the earlier migration to yabai, which took place outside Git. Subsequent changes simplified the Swift architecture and build scripts, renamed the Xcode project to YabaiBar, and updated the credits and license information.

The app icon and menu bar glyphs are unchanged from [AeroSpaceBar at b0e9d2c](https://github.com/rdrkr/AeroSpaceBar/tree/b0e9d2c/AeroSpaceBar). The upstream project also credits [VibeMeter](https://github.com/steipete/VibeMeter) for build automation inspiration and [Clean Architecture MVVM](https://github.com/kudoleh/iOS-Clean-Architecture-MVVM) for architectural inspiration.

### Third-party software

[yabai](https://github.com/asmvik/yabai) by Åsmund Vikane is installed separately. YabaiBar invokes its command-line interface. See the [yabai MIT notice](YabaiBar/Resources/Licenses/Yabai-MIT.txt). The original project used [AeroSpace](https://github.com/nikitabobko/AeroSpace) by Nikita Bobko, whose [MIT notice](YabaiBar/Resources/Licenses/AeroSpace-MIT.txt) is retained.

| Component | Credit | License |
| --- | --- | --- |
| [TOMLKit](https://github.com/LebJe/TOMLKit) | Jeff Lebrun | [MIT](YabaiBar/Resources/Licenses/TOMLKit-MIT.txt) |
| [toml++](https://github.com/marzer/tomlplusplus), included in TOMLKit | Mark Gillard | [MIT](YabaiBar/Resources/Licenses/TomlPlusPlus-MIT.txt) |
| [AsyncFileMonitor](https://github.com/rdrkr/AsyncFileMonitor) | Christian Tietze and the original RxFileMonitor contributors | [MIT](YabaiBar/Resources/Licenses/AsyncFileMonitor-MIT.txt) |
| [Swift Collections](https://github.com/apple/swift-collections), used by AsyncFileMonitor | Apple Inc. and the Swift project authors | [Apache 2.0 with Swift exception](YabaiBar/Resources/Licenses/SwiftCollections.txt) |
| [ModifiedCopyMacro](https://github.com/WilhelmOks/ModifiedCopyMacro) | Wilhelm Oks | [MIT](YabaiBar/Resources/Licenses/ModifiedCopyMacro-MIT.txt) |

### Distributing a build

When publishing a downloadable YabaiBar build, offer the complete corresponding source alongside it at no additional charge. Include the exact modifications, dependency information and scripts needed to build and install that version. Keep the license and notices with the distribution. See [AGPL sections 4–6](LICENSE) for the full terms.
