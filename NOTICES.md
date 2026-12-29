# YabaiBar notices

[AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar) © 2025–2026 [Ronen Druker](https://github.com/rdrkr). YabaiBar modifications © 2026 [Jakub Kubiak](https://github.com/Coderbeep).

YabaiBar is an independent modified version of AeroSpaceBar under the [GNU Affero General Public License, version 3](LICENSE). It is provided without warranty to the extent permitted by law. Existing copyright notices remain with their respective authors.

## Changes to AeroSpaceBar

- **22 August 2026** — Jakub Kubiak added real-time focus updates and changed how the bar distinguishes active and inactive workspaces in [the AeroSpaceBar fork](https://github.com/Coderbeep/AeroSpaceBar/commit/271509f6c7ae2838278dfbcdd9ab4c1b4ac2d1f9).
- **29 December 2026** — The local YabaiBar changes were recorded in Git as `local-yabaibar-import`. This is the snapshot date. The migration happened earlier outside Git. It replaced AeroSpace integration with yabai events and native Spaces, added per-display visibility handling, and removed the settings editor, license activation and updater.
- **29 December 2026** — The fork simplified the build scripts, removed obsolete release assets and settings, and updated the README and About window with credits and license information.

The app icon and menu bar glyphs are unchanged from [AeroSpaceBar at b0e9d2c](https://github.com/rdrkr/AeroSpaceBar/tree/b0e9d2c/AeroSpaceBar). The upstream project also credits [VibeMeter](https://github.com/steipete/VibeMeter) for build automation inspiration and [Clean Architecture MVVM](https://github.com/kudoleh/iOS-Clean-Architecture-MVVM) for architectural inspiration.

## Third-party software

[yabai](https://github.com/asmvik/yabai) by Åsmund Vikane is installed separately. YabaiBar invokes its command-line interface. See the [yabai MIT notice](AeroSpaceBar/Resources/Licenses/Yabai-MIT.txt). The original project used [AeroSpace](https://github.com/nikitabobko/AeroSpace) by Nikita Bobko, whose [MIT notice](AeroSpaceBar/Resources/Licenses/AeroSpace-MIT.txt) is retained.

| Component | Credit | License |
| --- | --- | --- |
| [TOMLKit](https://github.com/LebJe/TOMLKit) | Jeff Lebrun | [MIT](AeroSpaceBar/Resources/Licenses/TOMLKit-MIT.txt) |
| [toml++](https://github.com/marzer/tomlplusplus), included in TOMLKit | Mark Gillard | [MIT](AeroSpaceBar/Resources/Licenses/TomlPlusPlus-MIT.txt) |
| [AsyncFileMonitor](https://github.com/rdrkr/AsyncFileMonitor) | Christian Tietze and the original RxFileMonitor contributors | [MIT](AeroSpaceBar/Resources/Licenses/AsyncFileMonitor-MIT.txt) |
| [Swift Collections](https://github.com/apple/swift-collections), used by AsyncFileMonitor | Apple Inc. and the Swift project authors | [Apache 2.0 with Swift exception](AeroSpaceBar/Resources/Licenses/SwiftCollections.txt) |
| [ModifiedCopyMacro](https://github.com/WilhelmOks/ModifiedCopyMacro) | Wilhelm Oks | [MIT](AeroSpaceBar/Resources/Licenses/ModifiedCopyMacro-MIT.txt) |

## Distributing a build

When publishing a downloadable YabaiBar build, offer the complete corresponding source alongside it at no additional charge. Include the exact modifications, dependency information and scripts needed to build and install that version. Keep the license and notices with the distribution. See [AGPL sections 4–6](LICENSE) for the full terms.
