# YabaiBar

YabaiBar is a local macOS menu-bar companion for [yabai](https://github.com/asmvik/yabai). It shows native Spaces and their window icons on each display, and lets you focus a Space or window by clicking it. The right-hand menu-bar app group and Fn quick-hide behavior are retained from this Mac's existing setup.

This is a fork of [AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar) by Ronen Druker. It preserves the customized appearance while removing AeroSpace integration, the in-app settings editor, licensing, updates, and upstream release tooling. The fork remains under [AGPL-3.0](LICENSE).

## Requirements

- macOS 15.6 or newer
- yabai installed and running, with Accessibility permission
- “Displays have separate Spaces” enabled for multiple monitors

## Build and run

```bash
./Scripts/build.sh -c Debug
open build/Build/Products/Debug/YabaiBar.app
```

The app uses yabai's labeled signals for event-driven updates and a ten-second reconciliation for missed events. The app menu contains About and Quit; there is no settings window. The existing appearance is loaded from `~/.config/yabaibar/yabaibar.toml`. Changing the file reloads its supported values.

## Current source layout

- `Packages/Domain`: Space, window, group, appearance, and gateway types.
- `Packages/Data`: yabai event/snapshot client, TOML configuration, menu-bar capture, and icon cache.
- `Packages/Presentation`: per-display panels, workspace/group views, and their view models.
- `AeroSpaceBar`: app entry point, bundle metadata, and assets. The historical directory and Xcode scheme names remain for build compatibility.

Run maintained package tests with `./Scripts/test.sh`. A source-only backup should be made before large follow-up refactors because this local project is not a Git repository.

The app operates locally; it does not require an account or send workspace data to a server.
