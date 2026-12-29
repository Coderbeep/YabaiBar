# YabaiBar

YabaiBar shows macOS Spaces and window icons on each display. Click a Space or window to focus it through [yabai](https://github.com/asmvik/yabai). Hold Fn to hide the bar temporarily.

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

## Origins and license

YabaiBar grew out of [Ronen Druker’s AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar) and [Coderbeep’s fork](https://github.com/Coderbeep/AeroSpaceBar). The last recovered AeroSpace commit is [271509f](https://github.com/Coderbeep/AeroSpaceBar/commit/271509f6c7ae2838278dfbcdd9ab4c1b4ac2d1f9). The switch to yabai happened outside Git. The tag `local-yabaibar-import` marks the first saved YabaiBar source snapshot before repository cleanup.

YabaiBar retains the [AGPL-3.0 license](LICENSE).
