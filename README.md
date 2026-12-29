<!-- Copyright (c) 2026 AeroSpaceBar by Ronen Druker. -->

<img align="right" src="Artwork/YabaiBar.png" width="88" height="88" alt="YabaiBar icon">

# YabaiBar

YabaiBar puts your macOS Spaces in the menu bar. Each display shows its own Spaces
and the windows on them. Click a Space to switch to it, or click an app icon to
focus that window.

Hold **Fn** while pointing at the menu bar to hide the bar temporarily. In full
screen, the same gesture brings it back.

## Getting started

You’ll need macOS 15.6 or later, Xcode with Swift 6.2 or later, and
[yabai](https://github.com/asmvik/yabai) running with Accessibility permission.
If you use multiple displays, turn on **Displays have separate Spaces** in
System Settings → Desktop & Dock → Mission Control.

```sh
./Scripts/build.sh
open build/Build/Products/Release/YabaiBar.app
```

To launch YabaiBar at login, copy the built app to Applications and add it under
**System Settings → General → Login Items & Extensions**.

## Configuration

YabaiBar creates `~/.config/yabaibar/yabaibar.toml` on first launch. Edit that file
to change the appearance, hide empty Spaces, or choose a different quick-hide key.
Save the file to apply your changes.

## Credits and license

YabaiBar is an independent fork of [AeroSpaceBar](https://github.com/rdrkr/AeroSpaceBar)
by [Ronen Druker](https://github.com/rdrkr). The menu bar glyphs come from the original app.

[Jakub Kubiak](https://github.com/Coderbeep) added live focus updates in August 2026
and adapted the bar for [yabai](https://github.com/asmvik/yabai). The fork’s
29 December 2026 changes include a simpler Swift architecture and a new
[app icon](Artwork/).

AeroSpaceBar © 2025–2026 Ronen Druker. YabaiBar modifications © 2026 Jakub Kubiak.

You may modify and redistribute YabaiBar under the [GNU AGPL v3](LICENSE).
It comes without warranty, to the extent permitted by law.
[Third-party licenses](YabaiBar/Resources/Licenses/) are included with the app.
