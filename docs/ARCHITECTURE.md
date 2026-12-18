# Architecture

## Components

| Piece | Where it lives once installed | Role |
|---|---|---|
| `omarchy-dictation-justsay` | `~/.local/bin` (symlink) | Omarchy dictation-backend adapter. `omarchy-dictation` calls it from the configured push-to-talk/toggle keys. It serializes presses with a flock, refuses to start when preflight fails, ignores presses while Voxtype is `recording` or `transcribing`, and simply starts/stops Voxtype. |
| `justsay` (`codex-dictation` alias) | `~/.local/bin` (symlink) | CLI: install, activate, deactivate, status, health, preflight, shortcuts, cancel, doctor, watch, cleanup, switch-to-voxtype, rollback, uninstall. |
| `justsay-shortcuts` | `~/.local/share/justsay/bin` | Validates and manages `~/.config/justsay/shortcuts.json` and generates `~/.config/justsay/shortcuts.lua`, Omarchy's dictation-backend hook. |
| `shortcuts.json` / `shortcuts.lua` | `~/.config/justsay` | User shortcut configuration and the generated Lua hook. The hook replaces Omarchy's dictation keys while `justsay` is selected, disables Caps Lock lock/Compose only when Caps Lock is chosen, and never edits `~/.config/hypr`. |
| `justsay-asr.service` | `~/.config/systemd/user` | Runs `justsay-codex-bridge` on 127.0.0.1 only, with a local bearer key read from an env file (never on the command line) and systemd hardening. The bridge reads `~/.codex/auth.json`, uploads Voxtype's standard WAV directly, and calls the Codex Desktop transcribe endpoint over a keep-alive TLS connection prewarmed by `/healthz` while the user speaks. |
| `justsay-watch.service` | `~/.config/systemd/user` | Follows Voxtype's journal for `Transcription failed` and maps each one to a notification. It keeps the last error in `$XDG_RUNTIME_DIR`, which is never persisted. |
| `voxtype.service.d/justsay.conf` | drop-in | Loads `~/.config/justsay/server.env` (handing Voxtype `VOXTYPE_WHISPER_API_KEY`), sets `RUST_LOG=warn` so transcripts never reach the journal, and pulls in the two services above. The installer also sets Voxtype `output.mode = "paste"` so long/mixed text avoids the `wtype` 0.4/Chrome F1 keycode bug and first-character drops, and keeps `audio.sample_rate = 16000` so Voxtype's remote WAV plays at real-time speed. |
| `justsay-postprocess` | Voxtype `[output.post_process]` | Reads the transcript on stdin, applies optional `~/.config/justsay/dictionary.json` replacements, re-sanitizes to a single line, and writes to stdout. With no focused window it uses the clipboard, prints nothing and sends a notification. |
| `Widget.qml` + `manifest.json` | Omarchy shell plugin `justsay` | Bar icon. It watches Voxtype's state file (inotify) and polls `codex-dictation health --json`. |
| menu rows | `~/.config/omarchy/extensions/omarchy-menu.jsonc`, between markers | *Setup › Defaults › Dictation › Codex Dictation (cloud)*, *Remove › Dictation › Codex Dictation*. They also override the Voxtype row so that picking Voxtype restores local settings first. |

## Why these choices

- **Reuse Voxtype instead of replacing it.** Voxtype already handles recording, the OSD, paste-mode insertion with clipboard fallback, modifier-release waiting and cancellation. Its remote Whisper mode speaks the OpenAI `/v1/audio/transcriptions` shape, which the local bridge serves.
- **Customize shortcuts through Omarchy's backend hook.** Omarchy loads `~/.config/<backend>/shortcuts.lua` when a dictation backend is selected. Codex Dictation generates that file from `shortcuts.json`: it unbinds Omarchy's default dictation keys and binds the configured keys, so users can choose Caps Lock, a mouse side button, F9, a chord or nothing without editing `~/.config/hypr`. Switching to another backend/removing Codex Dictation restores Omarchy's defaults.
- **Edit keys instead of replacing the config.** `justsay-edit` changes individual `key = value` lines in exact TOML sections and records each original value, so deactivating restores only what Codex Dictation changed, even after you've edited other settings.
- **Language `auto`.** Voxtype's remote mode ignores language arrays and uses only the first entry. Leaving the language out lets the upstream detect zh, en and code-switched speech.
- **16 kHz capture.** Voxtype's remote-WAV path expects `audio.sample_rate = 16000`; on Voxtype 1.3.2 a higher rate such as 48000 can upload a WAV that plays 3x too slowly. The installer pins 16000 and `doctor` flags any other value.
- **No silent fallback.** If the bridge or upstream fails, Voxtype reports an error and inserts nothing. Codex Dictation never switches to a local model or a paid API.

## Failure matrix (verified on Omarchy 4.5 / Voxtype 1.3.2 / justsay-codex-bridge 0.4.2)

| Condition | What happens |
|---|---|
| Bridge stopped before recording | Preflight refuses to record and you get a notification. |
| Bridge killed mid-recording | Voxtype logs `Connection refused`, nothing is inserted, and the watcher sends a notification. systemd restarts the bridge. |
| Codex token expired or missing | Preflight refuses and asks you to run `codex login`. An upstream 401 turns into a notification. |
| Upstream unreachable or offline | The bridge returns 502, nothing is inserted, and you get a notification. Preflight also checks for a default route. |
| Wrong or missing local key | 401 from the bridge, and `codex-dictation doctor` flags a missing key file or mismatched local keys. |
| No speech or empty result | Nothing is typed. |
| No focused window | Text goes to the clipboard and you get a notification. |
| Key pressed during transcription | Ignored, with a notification. |
| Text containing newlines or escapes | Flattened to one line, with control characters stripped. |
