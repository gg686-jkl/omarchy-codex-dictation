# Troubleshooting and safety

## Safety behavior

- **One session at a time:** pressing a key while a transcription is in flight does nothing, so text can't be inserted twice.
- **Terminal-safe output:** text is flattened to a single line; newlines, control characters, ANSI/OSC escape sequences and bidi overrides are stripped, and Enter is never simulated. Dictating into a terminal cannot accidentally run a command.
- **No-focus protection:** with no focused input window, the text goes to the clipboard and you get a notification instead of blind typing.
- **Preflight:** before recording, Codex Dictation checks the local bridge, your Codex login (missing/expired) and basic network connectivity, so you don't talk into nothing.
- **Loud failures, no silent downgrade:** a bridge crash, timeout, rate limit or upstream error inserts nothing and sends a notification explaining why. systemd restarts a crashed bridge. Codex Dictation never quietly falls back to a local model or a paid API.
- **No persistent recordings/transcripts:** audio stays in memory (including a short-lived memory-backed capture file consumed once by the bridge). Neither Codex Dictation nor the bridge stores audio or transcripts.

## Common issues

| Symptom | Fix |
|---|---|
| "login expired" | run `codex login` (or open Codex once to refresh the login) |
| "cloud bridge is not running" | `systemctl --user restart justsay-asr`, then run `codex-dictation doctor` |
| nothing typed; text is on the clipboard | no input window had focus. Click into the input and paste. |
| works in some apps only | Voxtype types with `wtype`. See Voxtype's docs for `dotool` and other drivers. |
| Caps Lock toggles uppercase | ensure `codex-dictation doctor` reports `caps:none`; if `~/.config/hypr/input.lua` overrides `kb_options`, add `caps:none` there and run `hyprctl reload` |
| shortcut does nothing / duplicates | run `codex-dictation shortcuts show`, then `codex-dictation shortcuts apply`; check `hyprctl configerrors` |
| audio falls back to 16 kHz warning | install `parec` or fix `PIPEWIRE_NODE` / `justsay-mic-clean`; see [Audio](AUDIO.md) |
| invalid `shortcuts.json` | fix it or run `codex-dictation shortcuts reset` |

## Diagnostics and logs

```bash
codex-dictation status
codex-dictation health --json
codex-dictation doctor
codex-dictation shortcuts show
journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50
```

`codex-dictation doctor` checks Voxtype mode, the bridge identity, shortcut hook, Caps Lock state, clean-mic node, auto-submit, key-file permissions and loopback authentication. See [Architecture](ARCHITECTURE.md) for the failure matrix.

## Freeing the local Whisper model (optional)

Once cloud dictation works, Voxtype's local Whisper model is unused:

```bash
codex-dictation cleanup            # dry run: exact files, sizes, expected savings
codex-dictation cleanup --apply    # deletes only ~/.local/share/voxtype/models/ggml-*.bin
```

The command refuses to delete unless cloud mode is active and healthy. It touches nothing else: no Voxtype config, other engines' models, shared caches or `~/.codex/`. To return to offline dictation, download the model again with `voxtype setup --download`.
