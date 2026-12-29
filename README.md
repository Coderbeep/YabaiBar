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

The build script defaults to Release. Add `--clean` to rebuild from scratch. The Xcode project and scheme retain the name `AeroSpaceBar` for compatibility. Both configurations produce `YabaiBar.app`.

## Configuration

Edit `~/.config/yabaibar/yabaibar.toml` to change the appearance. The bar reloads supported values when the file changes. The app menu offers About and Quit.

YabaiBar listens to labeled yabai signals and checks the current state every ten seconds to recover from missed events. Workspace data stays on your Mac.

## Development

Run `./Scripts/test.sh` to test the three Swift packages. Run formatting and lint checks separately from builds.

- `AeroSpaceBar/` contains the app entry point, bundle metadata and artwork.
- `Packages/Domain/` defines Spaces, windows, groups and appearance.
- `Packages/Data/` handles yabai events, configuration, menu-bar capture and icon caching.
- `Packages/Presentation/` renders the panels and views for each display.

## Credits and license

AeroSpaceBar © 2025–2026 Ronen Druker. YabaiBar modifications © 2026 Jakub Kubiak. The app icon and menu bar glyphs come from AeroSpaceBar.

YabaiBar is free software. You may modify and redistribute it under the [GNU Affero General Public License, version 3](LICENSE). It comes without warranty, to the extent permitted by law.

See the [dated modification history and third-party credits](NOTICES.md). You can also read the license in **About YabaiBar**.
