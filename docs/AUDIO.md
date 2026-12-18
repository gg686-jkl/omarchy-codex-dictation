# Audio and microphone

Codex Dictation never runs local ASR and never needs a GPU. Voxtype handles recording state, OSD and output; the Codex Dictation adapter triggers Voxtype and the local bridge uploads the completed WAV for cloud transcription.

## How audio gets to the cloud

- Voxtype records from its configured input (the system default microphone unless you changed Voxtype's audio device) and sends its standard remote-WAV recording (16 kHz mono) to the local bridge. Keep `audio.sample_rate = 16000` (Voxtype's default): on Voxtype 1.3.2, a higher capture rate such as 48000 can produce a WAV that plays at the wrong speed (3x slower) and makes recognition fail.
- The bridge validates the WAV metadata and uploads it directly to `chatgpt.com/backend-api/transcribe` with Codex Desktop's request headers and your Codex login. There is no `ffmpeg` process, no parallel capture and no virtual microphone.
- No PipeWire/WebRTC clean-mic filter is installed or recommended. Earlier versions documented an optional `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf` with `PIPEWIRE_NODE=justsay-mic-clean`; that filter applied noise suppression/AGC/echo cancellation and could swallow speech onsets and degrade mixed Chinese/English recognition. Running `codex-dictation install` disables that legacy config (moving it to `~/.local/state/justsay/backups/disabled-60-justsay-webrtc-mic.conf`) and removes the override, returning to the raw default microphone path. Restart PipeWire if the old node is still listed: `systemctl --user restart pipewire pipewire-pulse`.
- The bridge logs only format/duration/byte metadata, never audio or transcript text. Audio is handled in memory; nothing is stored on persistent disk.

Check the audio path:

```bash
codex-dictation doctor
journalctl --user -u justsay-asr -n 10 -o cat
```

## Text insertion and Chrome

Codex Dictation configures Voxtype to use **paste mode** (`output.mode = "paste"`, `paste_keys = "auto"`, `restore_clipboard = true`) instead of per-character `type` mode:

- Paste mode copies the transcript to the clipboard and sends one paste keystroke: `Ctrl+V` in normal apps, `Ctrl+Shift+V` in terminals. It never presses Enter.
- This avoids a known `wtype` 0.4/Wayland Chromium bug: when a long text has many unique characters, `wtype` assigns sequential keycodes and one can land on keycode 59 (F1), which makes Chrome open `https://support.google.com/chrome` and drop the rest of the text. It also avoids first-character drops from virtual-keyboard keymap reloads.
- The original clipboard is restored in the background after pasting. If there is no focused input window, `justsay-postprocess` keeps the existing clipboard fallback and shows a notification.

You can verify the settings with:

```bash
codex-dictation doctor
```

## Longer recordings

Voxtype's `[audio] max_duration_secs` defaults to 60 seconds. To allow longer single dictations, raise it in `~/.config/voxtype/config.toml` (for example `300`) and restart `voxtype.service`:

```bash
systemctl --user restart voxtype.service
```

See [Configuration](CONFIGURATION.md) and [Troubleshooting](TROUBLESHOOTING.md).
