# Installation

Codex Dictation is a cloud dictation backend for Omarchy. It reuses Voxtype for recording, OSD and text insertion, and your existing ChatGPT/Codex login for transcription.

> **Warning:** it calls `chatgpt.com/backend-api/transcribe`, an **unofficial, reverse-engineered** endpoint that may change, rate-limit or stop working. It never silently falls back to a local model or paid API.

## Requirements

- Omarchy 4.x with **Voxtype** installed (*Install › AI › Dictation › Voxtype*)
- **Codex CLI** logged in: `codex login` (`~/.codex/auth.json` must exist); uses your ChatGPT subscription, not an API key
- Network access to ChatGPT; x86_64 or aarch64 Linux with `jq`, `curl`, `python3` (no `ffmpeg` or `parec` needed)

## Install

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # optional bar widget
```

Or from a clone: `git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh`

The installer is idempotent, needs no sudo, and repairs services, menu entries and bindings on re-run. Verify:

```bash
codex-dictation health          # expected: ok: ready
codex-dictation doctor          # checks bridge, login, shortcuts, audio rate, paste mode and Voxtype config
codex-dictation shortcuts show
```

The CLI is `codex-dictation`; `justsay` remains an alias. Plugin/backend id stays `justsay` for upgrades.

## AI agent install

Paste this into Claude Code, Codex or another terminal agent on your Omarchy machine:

```text
Set up Codex Dictation (https://github.com/gg686-jkl/omarchy-codex-dictation) on this Omarchy machine.

1. Check Omarchy 4.x (`omarchy-default-dictation`), Voxtype, and `~/.codex/auth.json`.
   If Voxtype is stopped, run `systemctl --user start voxtype.service`; if missing, tell me to install it from
   Omarchy menu › Install › AI › Dictation › Voxtype. If the Omarchy command is missing, stop and tell me.
   If login is missing, tell me to run `codex login` and wait. Never read, print or copy `~/.codex/` or
   `~/.config/justsay/server.env`.
2. Install: `omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes`
   (or `omarchy plugin update justsay --yes`), then run `~/.config/omarchy/plugins/justsay/install.sh`.
3. Verify: `codex-dictation health` must print `ok: ready`; if it reports login/offline, show me and stop.
   Run `codex-dictation doctor </dev/null` and report any line marked '!'. On failure read
   `journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50`, fix only installer-managed
   config, then run install.sh again.
4. Ask if I want the bar widget (`omarchy plugin enable justsay`).
5. Run `codex-dictation shortcuts show`, ask me to test dictation, and adjust keys with
   `codex-dictation shortcuts` (`preset`, `add`, `set`, `remove`) if needed.
6. After I confirm dictation works, show `codex-dictation cleanup`; ask before `codex-dictation cleanup --apply`.
No sudo, no editing `~/.config/hypr` (even for Caps Lock `kb_options` warnings from `input.lua` — report
them instead), and no unrelated changes.
```

## What the installer does

- Backs up the Voxtype config, menu extension and dictation backend to `~/.local/state/justsay/backups/`. A legacy WebRTC clean-mic PipeWire config is moved to `backups/disabled-60-justsay-webrtc-mic.conf`, and any old `PIPEWIRE_NODE` line is removed from `server.env`.
- Installs the CLI, adapter, bridge, post-processor and shortcut manager under `~/.local/share/justsay/`, linking commands into `~/.local/bin/`. No third-party ASR binary is downloaded.
- Creates `justsay-asr.service` (loopback only, local key in 0600 `server.env`) and `justsay-watch.service` (error notifications). The bridge reads `~/.codex/auth.json`, uploads Voxtype's WAV directly, and calls the transcribe endpoint over prewarmed keep-alive TLS.
- Changes only these Voxtype keys: `whisper.mode = "remote"`, `remote_endpoint`, `language = "auto"`, `remote_send_auto_language = false`, `remote_timeout_secs = 60`, `audio.sample_rate = 16000`, `output.mode = "paste"`, `output.paste_keys = "auto"`, `output.restore_clipboard = true`, `output.fallback_to_clipboard = true`, `output.auto_submit = false`, `text.smart_auto_submit = false`, plus `[output.post_process]`. Paste mode avoids the `wtype`/Chrome F1 bug and first-character drops; 16 kHz keeps the remote WAV at real speed. A drop-in supplies the local key and `RUST_LOG=warn`.
- Registers the Omarchy menu rows, selects `justsay` as backend, creates `shortcuts.json` if absent and generates `shortcuts.lua`. It never edits `~/.config/hypr/`.

## Switching back, rollback and uninstall

- **Back to local Voxtype:** *Setup › Defaults › Dictation › Voxtype*, or `codex-dictation switch-to-voxtype`.
- **Rollback:** `codex-dictation rollback` restores backed-up files byte-for-byte and removes the drop-in and shortcut hook.
- **Uninstall:** *Remove › Dictation › Codex Dictation*, or `codex-dictation uninstall`. Keeps backups/reports, `dictionary.json` and `shortcuts.json`.

See [Configuration](CONFIGURATION.md), [Audio](AUDIO.md), [Troubleshooting](TROUBLESHOOTING.md) and [Architecture](ARCHITECTURE.md).
