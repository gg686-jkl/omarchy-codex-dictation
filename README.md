# Codex Dictation

**English** · [中文](README.zh-CN.md)

**System-wide voice typing for [Omarchy](https://omarchy.org), powered by your ChatGPT/Codex subscription.** Hold a key in any app, speak, release, and the text appears at the cursor. No local model, GPU, `ffmpeg` or OpenAI API key.

> **Measured on real hardware:** 31 s Chinese/English audio transcribed in 2.7 s; 7.4 s clip in 1.1 s. 44 automated tests pass.

## Requirements

- **Omarchy 4.x** (Hyprland/Wayland) with **Voxtype** (`systemctl --user is-active voxtype`)
- **Codex CLI** logged in via `codex login` (uses `~/.codex/auth.json`, not an API key)
- `jq`, `curl`, `python3` and network access to ChatGPT

## Install

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay   # optional bar widget
```

Or from a clone: `git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh`

## Use

- Hold **Right Alt** to talk; **Alt+Space** toggles. Customize keys with `codex-dictation shortcuts` (e.g. `codex-dictation shortcuts preset capslock`).
- Check setup with `codex-dictation doctor`; cancel a recording with `codex-dictation cancel`.
- Output is one sanitized line and never presses Enter. Text is pasted (`Ctrl+V`, terminals `Ctrl+Shift+V`) and the original clipboard is restored. With no focused window, text goes to the clipboard with a notification.

## Why not local Whisper?

- Uses ChatGPT/Codex cloud transcription: strong on mixed Chinese/English and long sentences.
- No model download, GPU, VRAM or model loading. TLS is prewarmed while you speak; measured transcription takes 1–3 s for 7–31 s of speech.
- Audio goes to ChatGPT under your Codex login; the local bridge logs metadata only and stores no recordings or transcripts. Needs network and a logged-in Codex CLI.
- Need fully offline dictation? Use a local Whisper setup instead.

## Docs

- [Installation](docs/INSTALL.md) · [Configuration](docs/CONFIGURATION.md) · [Audio](docs/AUDIO.md) · [Troubleshooting](docs/TROUBLESHOOTING.md)
- [Architecture](docs/ARCHITECTURE.md) · [Development](docs/DEVELOPMENT.md) · [Third-party](THIRD_PARTY.md)

Transcription uses an unofficial ChatGPT endpoint and may change or be rate-limited; see [Install](docs/INSTALL.md). MIT. Not affiliated with OpenAI, Omarchy/37signals or Voxtype.
