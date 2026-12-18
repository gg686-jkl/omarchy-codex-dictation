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

## Measured results: cloud model, local-sized install

These are end-to-end closed-loop tests on the reference machine (Omarchy 4.5, Voxtype 1.3.2, built-in microphone and speakers). Test speech was played through the speakers and picked up by the microphone, then went through the real `Voxtype → bridge → ChatGPT transcribe → paste` path. No mocked recognizer or fake audio driver was used.

| Test | Audio | Measured result |
|---|---|---|
| Mixed Chinese/English, terminal paste | 7.4 s, 16 kHz WAV | Uploaded as **7.4 s**; upstream transcription **1.14 s**; text pasted into `foot` with no missing leading characters |
| Long Chinese/English, Chrome textarea | 31.0 s, 16 kHz WAV | Uploaded as **31.0 s** (991,256 bytes); upstream transcription **2.69 s**; complete 283-byte output, first and last sentences intact; no Chrome help-page redirect, no F1 keycode bug, no half-text loss |
| Keep-alive bridge | two consecutive requests | One reused TLS connection; connection is prewarmed while you speak |
| Automated checks | 44 tests + shellcheck | **44 passed, 0 failed**; shellcheck clean; CI green |

The test text is synthetic, so one brand name was acoustically misheard by the speaker-to-microphone loopback; no text was dropped, truncated or slowed by the pipeline. Real close-talk microphone input is cleaner.

## Why not local Whisper?

| | **Codex Dictation** | Typical local Whisper setup (whisper.cpp, faster-whisper, Voxtype local) |
|---|---|---|
| **Model & hardware** | Uses the ChatGPT/Codex cloud model through your existing login; **no local model, no GPU, no RAM/VRAM footprint** | Download hundreds of MB to several GB of model weights; large models need a GPU/VRAM for good speed; CPU-only is slower |
| **Startup / latency** | No model loading; the bridge prewarms its TLS connection while you speak. Measured upstream time: **1.1–2.7 s** for 7–31 s clips | Model must be loaded into memory; transcription time depends heavily on model size and hardware |
| **Chinese/English mixed speech** | Same cloud model used by Codex Desktop; the 31 s mixed test above came back complete and natural | Accuracy drops sharply with small models; good code-switching usually needs a large model and more compute |
| **Long text & safe insertion** | Paste mode avoids the `wtype` 0.4/Chrome F1 bug and first-character drops; original clipboard restored | Local output often uses the same `wtype` path; if configured in `type` mode it hits the same F1/Chrome and dropped-character bugs |
| **Disk & dependencies** | No Whisper weights, no `ffmpeg`, no `parec`; just `jq`, `curl`, `python3` | Model files, runtime/GPU libraries, and configuration to maintain |
| **Network & privacy** | Needs network and a logged-in ChatGPT/Codex account; audio is sent to ChatGPT for transcription. The local bridge logs only format/duration metadata and stores no recordings or transcripts | Fully offline; audio never leaves the machine |

**In short:** if you want local, offline-only dictation, use local Whisper. If you already pay for ChatGPT/Codex and want the cloud model's Chinese-English quality in any Omarchy app with a single hotkey, no GPU, no model downloads and no giant setup, Codex Dictation gives you the Codex Desktop transcription path with paste-safe output and a tiny local bridge.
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
