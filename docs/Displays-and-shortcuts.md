# Multiple displays and Space shortcuts

[yabai](https://github.com/asmvik/yabai) switches Spaces. Clicking a number in YabaiBar
asks yabai to focus that Space. If you already have keyboard shortcuts, keep using them.

## Multiple displays

In **System Settings → Desktop & Dock → Mission Control**, enable **Displays have separate Spaces**.
Log out and back in if prompted. For a consistent order, turn off **Automatically rearrange
Spaces based on most recent use**.

Open Mission Control (**Control + ↑**) and use **+** to add desktops on each display.
YabaiBar numbers them from **1** on each screen.

## Keyboard shortcuts

Use **Control + ← / →** to switch between adjacent Spaces. You can change these shortcuts
in **System Settings → Keyboard → Keyboard Shortcuts → Mission Control**.

For numbered shortcuts, [skhd](https://github.com/asmvik/skhd) can run yabai commands directly.
For example, add these lines to `~/.skhdrc` for **Left Option + 1** and **Left Option + 2**.
These commands require the [yabai scripting addition](https://github.com/asmvik/yabai/wiki/Installing-yabai-%28latest-release%29).

```text
lalt - 1 : /opt/homebrew/bin/yabai -m space --focus 1
lalt - 2 : /opt/homebrew/bin/yabai -m space --focus 2
```

Use the path from `command -v yabai` if yours differs. Run `skhd --start-service` on first setup
or `skhd --reload` if it’s already running.

**yabai uses global indexes.** If the second display has Spaces 5–8, YabaiBar shows them
as 1–4. Clicking **2** on that display focuses Space **6**. The shortcut above always focuses Space **2**.

<details>
<summary>Use the same number keys on each display</summary>

To make **Left Option + 2** select the second desktop on the display under the pointer, save this
as `~/.config/yabai/display-space.sh`. It uses `jq` to skip full-screen apps and find the global index.

```sh
#!/bin/sh
set -eu
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
case "${1:-}" in [1-9]) ;; *) exit 2 ;; esac

target=$(yabai -m query --spaces --display mouse |
    jq -er --argjson n "$1" '
        map(select(."is-native-fullscreen" == false))
        | sort_by(.index) | .[$n - 1].index // empty
    ')
yabai -m space --focus "$target"
```

Replace the bindings above with these and run `skhd --reload`. Repeat for additional numbers as needed.

```text
lalt - 1 : /bin/sh "$HOME/.config/yabai/display-space.sh" 1
lalt - 2 : /bin/sh "$HOME/.config/yabai/display-space.sh" 2
```

</details>
