# Installation

Codex Dictation is a cloud dictation backend for [Omarchy](https://omarchy.org). It reuses Voxtype for recording, OSD and text insertion, and reuses your existing ChatGPT/Codex login for transcription.

> **Warning:** transcription calls `chatgpt.com/backend-api/transcribe`, an **unofficial, reverse-engineered** ChatGPT endpoint. It may change, rate-limit or stop working at any time, and its use falls under your ChatGPT account terms. Codex Dictation never silently falls back to a local model or a paid API.

## Requirements

- Omarchy 4.x with **Voxtype** installed (*Install › AI › Dictation › Voxtype*)
- The **Codex CLI** logged in to ChatGPT (`codex login`; `~/.codex/auth.json` must exist). This uses your ChatGPT subscription, not an OpenAI API key.
- Network access to ChatGPT.
- x86_64 or aarch64 Linux with `jq`, `curl` and `python3` (already shipped by Omarchy; no `ffmpeg` or `parec` needed)

## Install

As an Omarchy plugin (recommended):

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # optional bar widget
```

Or from a clone:

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

The installer is idempotent: running it again repairs the setup without duplicating services, menu entries or bindings. It works entirely as your user and never uses sudo.

Verify the result:

```bash
codex-dictation health          # expected: ok: ready
codex-dictation doctor          # checks bridge, login, shortcuts, audio sample rate, paste mode and Voxtype config
codex-dictation shortcuts show  # current push-to-talk / toggle keys
```

The CLI is installed as `codex-dictation`; `justsay` remains as a compatible alias. The Omarchy plugin and backend id stay `justsay`, so existing installations upgrade in place.

## Let an AI agent install it

Paste this into Claude Code, Codex or another terminal agent running on your Omarchy machine:

```text
Set up Codex Dictation cloud dictation (https://github.com/gg686-jkl/omarchy-codex-dictation) on this Omarchy machine.

1. Check prerequisites: Omarchy 4.x (`omarchy-default-dictation` exists), Voxtype installed, and a
   Codex login (`~/.codex/auth.json` exists). If the Omarchy command is missing, stop and tell me this is
   not a supported Omarchy 4.x install. If Voxtype is installed but stopped, start it with
   `systemctl --user start voxtype.service`; if it is missing, tell me to install it from
   Omarchy menu › Install › AI › Dictation › Voxtype. If the login is missing, tell me to run
   `codex login`, then stop and wait for me. Never read, print or copy the contents of `~/.codex/`
   or `~/.config/justsay/server.env`.
2. Install: `omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes`
   (if it already exists, run `omarchy plugin update justsay --yes`), then run
   `~/.config/omarchy/plugins/justsay/install.sh`.
3. Verify: `codex-dictation health` must print `ok: ready`. If it reports a login or offline problem, show me
   the exact output and stop. Otherwise run `codex-dictation doctor </dev/null` and report any line marked '!'.
   If a check fails, read `journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50`, fix what the
   installer manages, then run install.sh again (it is idempotent).
4. Ask me whether to enable the bar widget (`omarchy plugin enable justsay`).
5. Run `codex-dictation shortcuts show`, then ask me to dictate with the configured shortcut and confirm
   the text appeared. If I want other keys, use `codex-dictation shortcuts preset capslock` or
   `codex-dictation shortcuts add/set/remove`.
6. Only after I confirm dictation works, show me `codex-dictation cleanup` (dry run) and ask before running
   `codex-dictation cleanup --apply` to delete the unused local Whisper model.
Do not use sudo, do not edit shortcut or input settings in ~/.config/hypr (manage shortcuts with
`codex-dictation shortcuts`), and do not modify unrelated files or settings. If `codex-dictation doctor`
warns about Caps Lock `kb_options` because of `~/.config/hypr/input.lua`, do not edit that file; report the
warning to me.
```

## What the installer changes

1. Backs up `~/.config/voxtype/config.toml`, the Omarchy menu extension and the default dictation backend to `~/.local/state/justsay/backups/`. If the legacy WebRTC clean-mic PipeWire config is present, it is moved to `backups/disabled-60-justsay-webrtc-mic.conf`, and any old `PIPEWIRE_NODE` line is removed from `~/.config/justsay/server.env`.
2. Installs Codex Dictation's CLI, adapter, Python bridge, post-processor and shortcut manager under `~/.local/share/justsay/`, then links the commands into `~/.local/bin/`. No third-party ASR binary is downloaded.
3. Creates `justsay-asr.service` (loopback only, local key in `~/.config/justsay/server.env` mode 0600) and `justsay-watch.service` (turns transcription errors into notifications). The bridge reads `~/.codex/auth.json`, uploads Voxtype's standard remote WAV directly and calls the transcribe endpoint using Codex Desktop's request protocol over a prewarmed keep-alive TLS connection.
4. Changes only these Voxtype keys: `whisper.mode = "remote"`, `remote_endpoint`, `language = "auto"`, `remote_send_auto_language = false`, `remote_timeout_secs = 60`, `audio.sample_rate = 16000`, `output.mode = "paste"`, `output.paste_keys = "auto"`, `output.restore_clipboard = true`, `output.fallback_to_clipboard = true`, `output.auto_submit = false`, `text.smart_auto_submit = false`, plus `[output.post_process]`. Paste mode avoids the `wtype`/Chrome F1 bug and first-character drops, and the 16 kHz capture rate keeps Voxtype's remote WAV at real-time speed. A drop-in supplies the local key and sets `RUST_LOG=warn` so transcripts stay out of the journal.
5. Registers the Omarchy menu rows and selects `justsay` as Omarchy's dictation backend.
6. Creates `~/.config/justsay/shortcuts.json` if absent and generates `~/.config/justsay/shortcuts.lua`, Omarchy's dictation-backend hook. It does **not** edit files under `~/.config/hypr/`.

## Switching back, rollback and uninstall

- **Back to local Voxtype:** *Setup › Defaults › Dictation › Voxtype*, or `codex-dictation switch-to-voxtype` (restores exactly the Voxtype keys Codex Dictation changed).
- **Rollback:** `codex-dictation rollback` restores the backed-up files byte-for-byte and removes the drop-in and generated shortcut hook.
- **Uninstall:** *Remove › Dictation › Codex Dictation*, or `codex-dictation uninstall`. Removes services, drop-in, key file, menu entries, commands and the generated shortcut hook, and makes Voxtype the default backend again. Backups/reports in `~/.local/state/justsay/`, plus your `dictionary.json` and `shortcuts.json`, are kept.

See [Configuration](CONFIGURATION.md), [Audio](AUDIO.md), [Troubleshooting](TROUBLESHOOTING.md) and [Architecture](ARCHITECTURE.md).
