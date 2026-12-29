# Multiple displays and Space shortcuts

YabaiBar numbers Spaces from **1 on each display**. With four desktops on each of two
monitors, both bars show **1 2 3 4**. To switch to **2** on the right, move the
pointer to the right monitor and press **Left Option + 2** with the shortcuts below.

## Set up the displays

1. In **System Settings → Displays**, extend the desktop across the monitors and arrange
   them to match your desk.
2. In **System Settings → Desktop & Dock → Mission Control**, turn on **Displays have
   separate Spaces** and turn off **Automatically rearrange Spaces based on most recent use**.
   Log out and back in if prompted.
3. Open Mission Control with **Control + ↑**. Use **+** on each display to add desktops.
   For the example below, create four on each.

YabaiBar picks up the layout from [yabai](https://github.com/asmvik/yabai).
To see every desktop while setting up, set `show-empty-spaces = true` in the existing
`[spaces]` section of `~/.config/yabaibar/yabaibar.toml`. Hiding an empty Space keeps its number reserved.

## Switch with macOS shortcuts

For previous and next Space, open **System Settings → Keyboard → Keyboard Shortcuts →
Mission Control**. Enable **Move left a space** and **Move right a space**.
The default shortcuts are **Control + ←** and **Control + →**.

You can also assign **Switch to Desktop 1**, **Switch to Desktop 2**, and so on.
Those target specific macOS desktops. To reuse the same four keys on every monitor, use the setup below.

## Switch by number on the display under the pointer

| Shortcut | Action |
| --- | --- |
| Left Option + 1–4 | Focus the corresponding desktop on the display under the pointer |
| Left Option + Shift + 1–4 | Move the focused window to that desktop |

[skhd](https://github.com/asmvik/skhd) handles the keys. A small shell script asks yabai
which Spaces belong to the display under the pointer. For example, if the right display
has yabai indexes **5, 6, 7, 8**, pressing **Left Option + 2** selects index **6**.

### Check the prerequisites

Start with yabai running. Install [skhd](https://github.com/asmvik/skhd#install) and grant it
access under **System Settings → Privacy & Security → Accessibility**.
Check that `command -v yabai skhd jq` prints a path for each tool.

Direct Space switching with `yabai -m space --focus` requires the
[yabai scripting addition](https://github.com/asmvik/yabai/wiki/Installing-yabai-%28latest-release%29).
If you prefer to keep the default macOS security settings, use the macOS shortcuts above.

### Create the helper

Create the directory with `mkdir -p ~/.config/yabai`. Save this as
`~/.config/yabai/display-space.sh`. If you already have a helper for these shortcuts,
keep it and skip any bindings you already use.

```sh
#!/bin/sh
set -eu
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"

case "${1:-}" in
    [1-9]) slot=$1 ;;
    *) exit 2 ;;
esac

target=$(yabai -m query --spaces --display mouse |
    jq -er --argjson slot "$slot" '
        map(select(."is-native-fullscreen" == false))
        | sort_by(.index)
        | .[$slot - 1].index // empty
    ')
[ -n "$target" ] || exit 1

case "${2:-focus}" in
    focus) yabai -m space --focus "$target" ;;
    move)  yabai -m window --space "$target" ;;
    *) exit 2 ;;
esac
```

Run `chmod +x ~/.config/yabai/display-space.sh`. The helper skips native full-screen apps,
just as YabaiBar does. If the requested desktop is missing, nothing moves.

### Bind the keys

Add these lines to your active skhd configuration, usually `~/.skhdrc` or
`~/.config/skhd/skhdrc`. Use one file and replace any conflicting bindings.
Omit the second group if you only want to switch Spaces.

```text
lalt - 1 : "$HOME/.config/yabai/display-space.sh" 1
lalt - 2 : "$HOME/.config/yabai/display-space.sh" 2
lalt - 3 : "$HOME/.config/yabai/display-space.sh" 3
lalt - 4 : "$HOME/.config/yabai/display-space.sh" 4

lalt + shift - 1 : "$HOME/.config/yabai/display-space.sh" 1 move
lalt + shift - 2 : "$HOME/.config/yabai/display-space.sh" 2 move
lalt + shift - 3 : "$HOME/.config/yabai/display-space.sh" 3 move
lalt + shift - 4 : "$HOME/.config/yabai/display-space.sh" 4 move
```

Run `skhd --start-service` on first setup. If skhd is already running, save the file
and run `skhd --reload`.

### Check the result

Move the pointer to each display in turn and press **Left Option + 2**.
Only the desktop on that display should change. If it doesn't, run
`~/.config/yabai/display-space.sh 2` in Terminal with the pointer on the target display.

- **The script works directly.** Check skhd’s Accessibility permission and look for duplicate bindings.
- **The wrong desktop opens.** Check for an older binding that calls `yabai -m space --focus 2`
  directly. That selects a global index.
- **Nothing changes.** Check that the display has a second desktop and that the scripting
  addition is loaded. Run `yabai -m query --spaces --display mouse` to inspect the available Spaces.
