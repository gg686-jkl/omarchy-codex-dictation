# Configuration

Codex Dictation is configured through a small set of files under `~/.config/justsay/` and `~/.config/voxtype/`. The installer owns the Voxtype keys; everything users normally change is managed by `codex-dictation` commands (the original `justsay` command remains as an alias).

## Usage

| Action | Default keys (customizable) |
|---|---|
| Start / finish dictation (toggle) | **Alt+Space** |
| Push-to-talk | hold **Right Alt** |
| Cancel current recording | middle-click the bar widget, or `codex-dictation cancel` |
| Diagnostics | right-click the bar widget, or `codex-dictation doctor` |
| Current state | `codex-dictation status` / `codex-dictation health` |

## Custom shortcuts

Shortcuts live in `~/.config/justsay/shortcuts.json` and are managed by `codex-dictation shortcuts`; you do not need to edit Hyprland configuration. Codex Dictation generates `~/.config/justsay/shortcuts.lua`, Omarchy's dictation-backend hook, which owns the dictation keys while Codex Dictation is selected.

```bash
codex-dictation shortcuts show                        # current keys and Caps Lock state
codex-dictation shortcuts preset capslock             # Caps Lock hold-to-talk + Alt+Space toggle
codex-dictation shortcuts preset default              # Omarchy defaults: Right Alt + Alt+Space
codex-dictation shortcuts add push-to-talk right-alt  # keep more than one push-to-talk key
codex-dictation shortcuts add push-to-talk mouse-back # mouse back/forward/middle buttons
codex-dictation shortcuts set toggle "SUPER + F9"     # any Hyprland key spec or chord
codex-dictation shortcuts remove push-to-talk capslock
codex-dictation shortcuts reset                       # back to defaults
codex-dictation shortcuts apply                       # regenerate + reload after editing the JSON
```

Kinds are `push-to-talk` (aliases: `push_to_talk`, `ptt`, `hold`) and `toggle`. Multiple keys can be listed with commas or separate arguments; use `none` to clear a list.

Friendly aliases:

- `capslock` -> `code:66`
- `right-alt` -> `ALT + Alt_R` (with AltGr handling)
- `left-alt`, `right-ctrl`, `left-ctrl`, `right-shift`, `left-shift`, `right-super`, `left-super`
- `mouse-back` (`mouse:275`), `mouse-forward` (`mouse:276`), `mouse-middle` (`mouse:274`)

Raw Hyprland key specs also work, for example `F9`, `SUPER + D`, `code:66`, `mouse:275`. Keys are validated before being written to the generated Lua file.

### Caps Lock details

- Selecting Caps Lock makes Codex Dictation add `caps:none` and remove Omarchy's `omarchy:shift_caps_compose` option in Hyprland so dictation never toggles uppercase. Removing Caps Lock from the config restores Omarchy's default Caps Lock behaviour.
- Caps Lock's normal lock and Shift+CapsLock Compose are therefore disabled while it is a dictation key. Shift still types uppercase letters.
- If you override `kb_options` in `~/.config/hypr/input.lua`, add `caps:none` to that value when using Caps Lock. `codex-dictation shortcuts show` and `codex-dictation doctor` detect and warn about this.
- Shortcuts belong to the Codex Dictation backend: switching to another dictation backend automatically restores Omarchy's default bindings. Uninstalling Codex Dictation or rolling back removes the generated hook.

## Custom dictionary

For technical terms or Chinese/English mixed speech that ASR occasionally misspells, create `~/.config/justsay/dictionary.json` (changes apply immediately, no restart needed):

```json
{
  "opencc": "t2s",
  "replacements": {
    "vox type": "Voxtype",
    "codex dictation": "Codex Dictation",
    "omarchy": "Omarchy"
  }
}
```

Set `"opencc": "t2s"` (requires [OpenCC](https://github.com/BYVoid/OpenCC), e.g. `opencc` on Arch) to force Traditional Chinese output into Simplified Chinese while leaving English untouched; omit it if you don't need script conversion. ASCII keys match case-insensitively on word boundaries; non-ASCII keys match substrings. Longer phrases run first, and output is re-sanitized so newlines or control characters are never inserted. Invalid JSON fails open safely.

## Files

| Path | Purpose |
|---|---|
| `~/.config/justsay/shortcuts.json` | User shortcut preferences (kept across uninstall/reinstall). |
| `~/.config/justsay/shortcuts.lua` | Generated hook for Omarchy's dictation backend; do not edit by hand. |
| `~/.config/justsay/dictionary.json` | Optional replacement rules and OpenCC profile. |
| `~/.config/justsay/server.env` | Loopback port and local bridge key (mode 0600). Managed by the installer. |
| `~/.config/voxtype/config.toml` | Voxtype settings changed by the installer; original values are stored in `~/.local/state/justsay/state.json`. |

See [Audio](AUDIO.md), [Troubleshooting](TROUBLESHOOTING.md) and [Install](INSTALL.md).
