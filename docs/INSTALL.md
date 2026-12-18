# Installation

Codex Dictation is a cloud dictation backend for [Omarchy](https://omarchy.org). It reuses Voxtype for recording, OSD and text insertion, and reuses your existing ChatGPT/Codex login for transcription.

> **Warning:** transcription calls `chatgpt.com/backend-api/transcribe`, an **unofficial, reverse-engineered** ChatGPT endpoint. It may change, rate-limit or stop working at any time, and its use falls under your ChatGPT account terms. Codex Dictation never silently falls back to a local model or a paid API.

## Requirements

- Omarchy 4.x with **Voxtype** installed (*Install › AI › Dictation › Voxtype*)
- The **Codex CLI** logged in to ChatGPT (`codex login`; `~/.codex/auth.json` must exist). This uses your ChatGPT subscription, not an OpenAI API key.
- Network access to ChatGPT.
- x86_64 or aarch64 Linux with `jq`, `curl` and `python3` (already shipped by Omarchy; no `ffmpeg` needed)
- Optional: `parec` (PipeWire/PulseAudio) for the 48 kHz parallel microphone capture; without it Codex Dictation falls back to Voxtype's 16 kHz WAV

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
codex-dictation doctor          # checks bridge, login, shortcuts, microphone and Voxtype config
codex-dictation shortcuts show  # current push-to-talk / toggle keys
```

The CLI is installed as `codex-dictation`; `justsay` remains as a compatible alias. The Omarchy plugin and backend id stay `justsay`, so existing installations upgrade in place.

## Let an AI agent install it

Paste this into Claude Code, Codex or another terminal agent running on your Omarchy machine:

```text
Set up Codex Dictation cloud dictation (https://github.com/gg686-jkl/omarchy-codex-dictation) on this Omarchy machine.

1. Check prerequisites: Omarchy 4.x (omarchy-default-dictation exists), Voxtype installed and
   `systemctl --user is-active voxtype` active, and a Codex login (~/.codex/auth.json exists).
   If Voxtype is missing, tell me to install it from Omarchy menu › Install › AI › Dictation › Voxtype.
   If the login is missing, tell me to run `codex login`, then stop and wait for me.
   Never read, print or copy the contents of ~/.codex/.
2. Install: `omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes`
   (if it already exists, run `omarchy plugin update justsay`), then run
   `~/.config/omarchy/plugins/justsay/install.sh`.
3. Verify: `codex-dictation health` must print `ok: ready`. Run `codex-dictation doctor </dev/null` and report any
   line marked '!'. If something fails, read `journalctl --user -u justsay-asr -u voxtype -n 50`
   and fix it, then run install.sh again (it is idempotent).
4. Ask me whether to enable the bar widget (`omarchy plugin enable justsay`).
5. Ask me to dictate with the configured shortcut and confirm the text appeared. If I want other
   keys, use `codex-dictation shortcuts preset capslock` or `codex-dictation shortcuts add/set/remove`.
6. Only after I confirm dictation works, show me `codex-dictation cleanup` (dry run) and ask before running
   `codex-dictation cleanup --apply` to delete the unused local Whisper model.
Do not use sudo, do not edit shortcut or input settings in ~/.config/hypr (manage shortcuts with
`codex-dictation shortcuts`), and do not touch files outside what Codex Dictation's installer manages.
```

## What the installer changes

1. Backs up `~/.config/voxtype/config.toml`, the Omarchy menu extension and the default dictation backend to `~/.local/state/justsay/backups/`.
2. Installs the built-in Python bridge (`justsay-codex-bridge`) and shortcut manager (`justsay-shortcuts`) under `~/.local/share/justsay/bin/`. No third-party ASR binary is downloaded.
3. Creates `justsay-asr.service` (loopback only, local key in `~/.config/justsay/server.env` mode 0600) and `justsay-watch.service` (turns transcription errors into notifications). The bridge reads `~/.codex/auth.json`, wraps the 48 kHz mono PCM capture in WAV in memory and calls the transcribe endpoint using Codex Desktop's request protocol over a prewarmed keep-alive TLS connection.
4. Changes only these Voxtype keys: `whisper.mode = "remote"`, `remote_endpoint`, `language = "auto"`, `remote_send_auto_language = false`, `remote_timeout_secs = 60`, `audio.sample_rate = 48000`, `output.fallback_to_clipboard = true`, `output.auto_submit = false`, `text.smart_auto_submit = false`, plus `[output.post_process]`. While recording, the adapter captures the clean microphone at 48 kHz in parallel; the bridge consumes that capture once. A drop-in supplies the local key and sets `RUST_LOG=warn` so transcripts stay out of the journal.
5. Registers the Omarchy menu rows and selects `justsay` as Omarchy's dictation backend.
6. Creates `~/.config/justsay/shortcuts.json` if absent and generates `~/.config/justsay/shortcuts.lua`, Omarchy's dictation-backend hook. It does **not** edit files under `~/.config/hypr/`.

## Switching back, rollback and uninstall

- **Back to local Voxtype:** *Setup › Defaults › Dictation › Voxtype*, or `codex-dictation switch-to-voxtype` (restores exactly the Voxtype keys Codex Dictation changed).
- **Rollback:** `codex-dictation rollback` restores the backed-up files byte-for-byte and removes the generated shortcut hook.
- **Uninstall:** *Remove › Dictation › Codex Dictation*, or `codex-dictation uninstall`. Removes services, drop-in, key file, menu entries, commands and the generated shortcut hook, and makes Voxtype the default backend again. Backups/reports in `~/.local/state/justsay/`, plus your `dictionary.json` and `shortcuts.json`, are kept.

See [Configuration](CONFIGURATION.md), [Audio](AUDIO.md), [Troubleshooting](TROUBLESHOOTING.md) and [Architecture](ARCHITECTURE.md).
