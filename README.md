<!-- Copyright (c) 2026 AeroSpaceBar by Ronen Druker. -->

<img align="right" src="Artwork/YabaiBar.png" width="72" height="72" alt="">

# YabaiBar

Switch Spaces and focus windows from the macOS menu bar.

YabaiBar is an independent fork of [AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar)
adapted for [yabai](https://github.com/asmvik/yabai).

![YabaiBar preview with ten apps across seven Spaces. Space 2 is active with VS Code, kitty and ChatGPT.](Artwork/MenuBar.png)

Each display shows its own Spaces. Click a number to switch Spaces or an app
icon to focus a window. Hold **Fn** over the menu bar to hide YabaiBar
temporarily or show it in full screen.

## Installation

You’ll need macOS 15.6 or later, Xcode with Swift 6.2 or later, and
[yabai](https://github.com/asmvik/yabai) running with Accessibility permission.

Run these commands from the project directory to build and launch YabaiBar.

```sh
./Scripts/build.sh
open build/Build/Products/Release/YabaiBar.app
```

To start YabaiBar at login, copy the built app to **Applications** and add it
under **System Settings → General → Login Items & Extensions**.

For multiple displays, enable **Displays have separate Spaces** under
**System Settings → Desktop & Dock → Mission Control**.

## Configuration

YabaiBar creates `~/.config/yabaibar/yabaibar.toml` on first launch.
Edit it to change the appearance, hide empty Spaces, or choose a different
quick-hide key. Changes take effect when you save.

## License

AeroSpaceBar © 2025–2026 [Ronen Druker](https://github.com/rdrkr).<br>
YabaiBar © 2026 [Jakub Kubiak](https://github.com/Coderbeep). Modified 29 December 2026.

[GNU AGPL v3](LICENSE) · [Third-party licenses](YabaiBar/Resources/Licenses/)
