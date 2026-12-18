# Troubleshooting and safety

## Safety behavior

- **One session at a time:** pressing a key while a transcription is in flight does nothing, so text can't be inserted twice.
- **Terminal-safe output:** text is flattened to a single line; newlines, control characters, ANSI/OSC escape sequences and bidi overrides are stripped, and Enter is never simulated. Dictating into a terminal cannot accidentally run a command.
- **No-focus protection:** with no focused input window, the text goes to the clipboard and you get a notification instead of blind typing.
- **Preflight:** before recording, Codex Dictation checks the local bridge, your Codex login (missing/expired) and basic network connectivity, so you don't talk into nothing.
- **Loud failures, no silent downgrade:** a bridge crash, timeout, rate limit or upstream error inserts nothing and sends a notification explaining why. systemd restarts a crashed bridge. Codex Dictation never quietly falls back to a local model or a paid API.
- **No persistent recordings/transcripts:** audio stays in memory; neither Codex Dictation nor the bridge stores audio or transcripts.

## Common issues

| Symptom | Fix |
|---|---|
| "login expired" | run `codex login` (or open Codex once to refresh the login) |
| "cloud bridge is not running" | run `codex-dictation install` to repair the unit, or `systemctl --user reset-failed justsay-asr && systemctl --user start justsay-asr`; then run `codex-dictation doctor` |
| nothing typed; text is on the clipboard | no input window had focus. Click into the input and paste. |
| works in some apps only | ensure `output.mode = "paste"` (run `codex-dictation install`); paste mode works in Chrome/terminals without `wtype` per-character typing |
| Chrome opens `support.google.com/chrome` / long text only half inserted | `wtype` 0.4 assigns long mixed text to keycode 59 (F1). Run `codex-dictation install` to switch Voxtype to paste mode. |
| dropped words / mixed Chinese-English accuracy poor | Run `codex-dictation install`; it restores `audio.sample_rate = 16000`, removes the legacy WebRTC clean-mic config and `PIPEWIRE_NODE` override, and switches to paste mode. See [Audio](AUDIO.md). |
| Caps Lock toggles uppercase | ensure `codex-dictation doctor` reports `caps:none`; if `~/.config/hypr/input.lua` overrides `kb_options`, add `caps:none` there and run `hyprctl reload` |
| shortcut does nothing / duplicates | run `codex-dictation shortcuts show`, then `codex-dictation shortcuts apply`; check `hyprctl configerrors` |
| invalid `shortcuts.json` | fix it or run `codex-dictation shortcuts reset` |

## Diagnostics and logs

```bash
codex-dictation status
codex-dictation health --json
codex-dictation doctor
codex-dictation shortcuts show
journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50
```

`codex-dictation doctor` checks Voxtype mode, audio sample rate (16000), paste output mode, shortcut hook, Caps Lock state, bridge identity, auto-submit, key-file permissions, local key consistency and loopback authentication. See [Architecture](ARCHITECTURE.md) for the failure matrix.

## Freeing the local Whisper model (optional)

Once cloud dictation works, Voxtype's local Whisper model is unused:

```bash
codex-dictation cleanup            # dry run: exact files, sizes, expected savings
codex-dictation cleanup --apply    # deletes only ~/.local/share/voxtype/models/ggml-*.bin
```

The command refuses to delete unless cloud mode is active and healthy. It touches nothing else: no Voxtype config, other engines' models, shared caches or `~/.codex/`. To return to offline dictation, download the model again with `voxtype setup --download`.
