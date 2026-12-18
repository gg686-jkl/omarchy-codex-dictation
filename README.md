# Codex Dictation

**English** · [中文](README.zh-CN.md)

**System-wide voice typing for [Omarchy](https://omarchy.org), powered by your ChatGPT/Codex subscription.** Hold a key in any app — browser, terminal, editor, chat — speak, release, and the text appears at the cursor. No local model, no GPU, no OpenAI API key.

| At a glance | |
|---|---|
| **Where it works** | Any app on Omarchy, typing at the focused cursor |
| **How it transcribes** | ChatGPT/Codex cloud via the Codex Desktop protocol |
| **What you need** | Omarchy 4.x, Voxtype, a logged-in Codex CLI |
| **What you don't need** | Local Whisper/ASR, a GPU, or a paid API key |

## Requirements

- **Omarchy 4.x** (Arch Linux, Hyprland/Wayland)
- **Voxtype** installed and running: *Install › AI › Dictation › Voxtype*; verify with `systemctl --user is-active voxtype`
- **Codex CLI logged in to ChatGPT**: run `codex login` once. It uses your existing ChatGPT subscription (`~/.codex/auth.json`), not an OpenAI API key.
- **`jq`, `curl`, `python3`**: already included with Omarchy (no `ffmpeg` or `parec` required)
- **Network access to ChatGPT**; no local ASR model or GPU is installed or started

## Install

As an Omarchy plugin (the plugin id remains `justsay` for upgrade compatibility):

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # optional bar widget
```

Or from a clone:

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

## Use

- Hold **Right Alt** in any app, speak, and release. Or press **Alt+Space** to toggle.
- Prefer Caps Lock or another key: `codex-dictation shortcuts preset capslock` or `codex-dictation shortcuts` (supports mouse side buttons, F-keys and Hyprland chords).
- Check the setup: `codex-dictation doctor`. Cancel a recording: `codex-dictation cancel`.
- Output is single-line and never presses Enter. Voxtype inserts it in **paste mode** (`Ctrl+V`, terminals `Ctrl+Shift+V`) to avoid the `wtype`/Chrome F1 bug and first-character drops; the original clipboard is restored. With no focused input window, text stays on the clipboard and you get a notification.

## Documentation

- [Installation, update and uninstall](docs/INSTALL.md)
- [Configuration and shortcuts](docs/CONFIGURATION.md)
- [Audio and microphone](docs/AUDIO.md)
- [Troubleshooting and safety](docs/TROUBLESHOOTING.md)
- [Development and tests](docs/DEVELOPMENT.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Third-party components](THIRD_PARTY.md)

Transcription uses an unofficial ChatGPT endpoint and may change or be rate-limited; see [Installation](docs/INSTALL.md#installation).

## License

MIT. Codex Dictation is not affiliated with OpenAI, Omarchy/37signals or Voxtype.
