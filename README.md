# Codex Dictation

**English** · [中文](README.zh-CN.md)

**System-wide voice typing for [Omarchy](https://omarchy.org), powered by your ChatGPT/Codex subscription.** Hold a key in any app — browser, terminal, editor, chat — speak, release, and the text appears at the cursor. No local model, no GPU, no OpenAI API key.

| At a glance | |
|---|---|
| **Where it works** | Any app on Omarchy, typing at the focused cursor |
| **How it transcribes** | ChatGPT/Codex cloud via the Codex Desktop protocol |
| **What you need** | Omarchy 4.x, Voxtype, a logged-in Codex CLI |
| **What you don't need** | Local Whisper/ASR, a GPU, or a paid API key |
| **Measured** | 31 s mixed Chinese/English in, 2.7 s cloud transcription, complete text inserted in Chrome |

## Why Codex Dictation?

Local dictation is private and offline, but getting strong Chinese-English mixed recognition usually means downloading a multi-gigabyte model, giving it a GPU, and tuning the whole stack. Codex Dictation takes a different route: it uses ChatGPT/Codex cloud transcription through your existing Codex login, then inserts the result directly at the cursor in any Omarchy app.

### Measured on real hardware

Reference setup: Omarchy 4.5, Voxtype 1.3.2, built-in microphone and speakers. Audio was played through the speakers and captured by the microphone, then transcribed through the real bridge and inserted into the target app.

| Scenario | Audio | Transcription | Result |
|---|---|---|---|
| Chinese-English mixed paragraph | 31.0 s | **2.7 s** | Complete insertion into Chrome |
| Chinese-English mixed sentence | 7.4 s | **1.1 s** | Inserted into a terminal with the terminal shortcut |
| Automated checks | — | — | **44 tests passed, 0 failed; CI green** |

Results are from real end-to-end runs on this machine; latency depends on network and microphone. The bridge keeps a TLS connection warm while you speak, so transcription starts immediately after you release the key.

### Codex Dictation vs local Whisper

| | **Codex Dictation** | **Local Whisper** (whisper.cpp, faster-whisper, Voxtype local) |
|---|---|---|
| **Recognition quality** | ChatGPT/Codex cloud transcription, strong on mixed Chinese/English and long sentences | Depends on model size; small models struggle with mixed language, large models need more compute |
| **Hardware** | No GPU, no VRAM, no local model RAM | GPU strongly recommended for large models; CPU-only is slower |
| **Install footprint** | No model weights, no ffmpeg or extra runtime; a small local bridge | Multi-hundred-MB to multi-GB model downloads plus runtime and config |
| **Response time** | No model loading; measured 1–3 s for 7–31 s of speech; TLS prewarmed during speech | Model loading plus inference; varies with hardware and model |
| **Long text** | Inserts the full result with one paste, works in Chrome and terminals, restores the original clipboard | Also possible, but usually requires extra configuration of the output path |
| **Privacy** | Audio goes to ChatGPT under your Codex login; the bridge logs only metadata and stores no recordings or transcripts | Fully offline; nothing leaves your machine |
| **Account/network** | Needs network and a logged-in Codex CLI; uses your existing subscription, no API key | Works offline, no account required |

**Choose Codex Dictation if** you already use ChatGPT/Codex, want high-quality Chinese-English dictation in every Omarchy app, and would rather not spend GPU cycles or download local models. **Choose local Whisper if** you need fully offline operation.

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
- Output is single-line and never presses Enter. Voxtype inserts it in **paste mode** (`Ctrl+V`, terminals `Ctrl+Shift+V`), works reliably in Chrome and terminals, and restores the original clipboard. With no focused input window, text stays on the clipboard and you get a notification.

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
