# Configuration

Configuration lives in `~/.config/justsay/` and `~/.config/voxtype/`. The installer owns the Voxtype keys; use `codex-dictation` commands for normal changes (`justsay` is an alias).

## Usage

| Action | Default |
|---|---|
| Push-to-talk | Hold **Right Alt** |
| Toggle dictation | **Alt+Space** |
| Cancel recording | Middle-click bar widget, or `codex-dictation cancel` |
| Diagnostics | Right-click bar widget, or `codex-dictation doctor` |
| Status | `codex-dictation status` / `codex-dictation health` |

## Shortcuts

Shortcuts are stored in `~/.config/justsay/shortcuts.json`; `codex-dictation` generates Omarchy's `shortcuts.lua` hook. Do not edit Hyprland config.

```bash
codex-dictation shortcuts show
codex-dictation shortcuts preset capslock   # Caps Lock hold + Alt+Space
codex-dictation shortcuts preset default    # Right Alt + Alt+Space
codex-dictation shortcuts add push-to-talk mouse-back
codex-dictation shortcuts set toggle "SUPER + F9"
codex-dictation shortcuts remove push-to-talk capslock
codex-dictation shortcuts reset | apply
```

Aliases include `capslock`, `right-alt`, `left-alt`, `right-ctrl`, `left-ctrl`, `right-shift`, `left-shift`, `right-super`, `left-super`, `mouse-back`, `mouse-forward`, `mouse-middle`. Raw Hyprland specs like `F9`, `SUPER + D`, `code:66`, `mouse:275` also work.

### Caps Lock

- Choosing Caps Lock adds `caps:none` and removes `omarchy:shift_caps_compose`; removing Caps Lock restores Omarchy defaults. Shift still types uppercase.
- If `~/.config/hypr/input.lua` overrides `kb_options`, add `caps:none` there; `shortcuts show` and `doctor` warn about this.

## Dictionary

Create `~/.config/justsay/dictionary.json` to correct recurring terms (applies immediately):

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

`opencc` (`t2s`) requires the `opencc` package and converts Traditional Chinese only. ASCII keys are case-insensitive word matches; non-ASCII keys match substrings; longer keys run first; output is sanitized again. Invalid JSON is ignored safely.

## Files

| Path | Purpose |
|---|---|
| `~/.config/justsay/shortcuts.json` | Shortcut preferences (kept on uninstall/reinstall). |
| `~/.config/justsay/shortcuts.lua` | Generated Omarchy hook; do not edit. |
| `~/.config/justsay/dictionary.json` | Optional replacement rules and OpenCC profile. |
| `~/.config/justsay/server.env` | Loopback port and bridge keys (0600), managed by installer. |
| `~/.config/voxtype/config.toml` | Voxtype settings changed by installer; originals in `~/.local/state/justsay/state.json`. |

See [Audio](AUDIO.md), [Troubleshooting](TROUBLESHOOTING.md) and [Install](INSTALL.md).
