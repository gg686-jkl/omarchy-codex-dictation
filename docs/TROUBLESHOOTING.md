# Troubleshooting and safety

## Safety

- **One session at a time:** `flock` serializes presses; presses during recording or transcription are ignored.
- **Terminal-safe output:** flattened to one line; newlines, control characters, ANSI/OSC escapes and bidi overrides are stripped; Enter is never simulated.
- **No-focus protection:** with no focused window, text goes to the clipboard with a notification instead of blind typing.
- **Loud failures:** bridge/upstream errors insert nothing and send a notification; no silent fallback to local or paid ASR. No recordings or transcripts are persisted.

## Common issues

| Symptom | Fix |
|---|---|
| "login expired" | run `codex login` |
| "cloud bridge is not running" | run `codex-dictation install`, or `systemctl --user reset-failed justsay-asr && systemctl --user start justsay-asr`; then `codex-dictation doctor` |
| nothing typed; text is on the clipboard | no focused input window; click into the field and paste |
| Chrome opens `support.google.com/chrome` / long text cut off | ensure `output.mode = "paste"` by running `codex-dictation install` |
| dropped words / mixed Chinese-English accuracy poor | run `codex-dictation install`; it restores `audio.sample_rate = 16000`, removes the legacy WebRTC config and `PIPEWIRE_NODE`, and switches to paste mode |
| Caps Lock toggles uppercase | check `codex-dictation doctor`; add `caps:none` to `kb_options` in `~/.config/hypr/input.lua` if overridden, then `hyprctl reload` |
| shortcut does nothing / duplicates | `codex-dictation shortcuts show`, then `shortcuts apply`; check `hyprctl configerrors` |
| invalid `shortcuts.json` | fix it or run `codex-dictation shortcuts reset` |

## Diagnostics

```bash
codex-dictation status
codex-dictation health --json
codex-dictation doctor
codex-dictation shortcuts show
journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50
```

`doctor` checks Voxtype mode, sample rate (16000), paste mode, shortcut hook, Caps Lock state, bridge identity, auto-submit, key permissions, local key match and loopback auth. See [Architecture](ARCHITECTURE.md) for failure behavior.

## Free the unused local Whisper model (optional)

```bash
codex-dictation cleanup            # dry run: exact files and sizes
codex-dictation cleanup --apply    # deletes only ~/.local/share/voxtype/models/ggml-*.bin
```

It refuses unless cloud mode is active and healthy and touches nothing else (no Voxtype config, other models, caches or `~/.codex/`). Restore offline dictation later with `voxtype setup --download`.
