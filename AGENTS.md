# YabaiBar development notes

YabaiBar is a local macOS menu-bar app for yabai. Keep the code proportional to the features in use: per-display Space/window indicators, the existing right-side menu-bar group, wallpaper styling, fullscreen visibility, and Fn quick-hide. Do not reintroduce AeroSpace integration, licensing, an updater, an in-app settings editor, or generic settings abstractions.

## Build and checks

- Build the app after every source change: `./Scripts/build.sh -c Debug`.
- Run relevant package tests: `./Scripts/test.sh` or `xcrun swift test` in a package.
- Format changed Swift files with `swiftformat` and lint with `swiftlint lint --no-cache`.
- Update `README.md` when features, dependencies, or project layout change.

Use full Xcode with Swift 6.2 or later. The app target is still named `AeroSpaceBar` in `AeroSpaceBar.xcodeproj` for compatibility; the product is `YabaiBar.app`.

## Design constraints

- Preserve the user's existing `~/.config/yabaibar/yabaibar.toml` values and visible styling.
- Keep event processing ordered so an old yabai snapshot cannot overwrite newer focus state.
- Keep display mapping tied to stable display UUIDs, not incidental enumeration order.
- Prefer direct, readable code over one-method wrappers and configuration options the bar does not use.
- Keep public APIs documented, use Swift concurrency, and avoid force unwraps.
- Use `LocalizedStringResource` for user-visible text.
- Keep the current app running until a replacement build and relevant tests pass; avoid restarting yabai when changing only the bar.
