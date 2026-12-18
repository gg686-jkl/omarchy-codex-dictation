# Audio and microphone

Codex Dictation never runs local ASR and needs no GPU. Voxtype handles recording, OSD and output; the adapter triggers it and the local bridge uploads the finished WAV.

## Audio path

- Voxtype records from its configured input (the default microphone unless changed) and sends a 16 kHz mono remote WAV. Keep `audio.sample_rate = 16000`: on Voxtype 1.3.2, higher rates like 48000 can upload a WAV that plays 3× too slowly and fails recognition.
- The bridge validates the WAV and uploads it directly to `chatgpt.com/backend-api/transcribe` using Codex Desktop headers and your login. No `ffmpeg`, no parallel capture, no virtual microphone.
- No WebRTC clean-mic filter is installed or recommended. Old installs may have `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf` and `PIPEWIRE_NODE=justsay-mic-clean`; `codex-dictation install` moves the config to `~/.local/state/justsay/backups/disabled-60-justsay-webrtc-mic.conf` and removes the override. Restart PipeWire if the old node remains: `systemctl --user restart pipewire pipewire-pulse`.
- The bridge logs only format/duration/size metadata; no audio or transcript is persisted.

## Paste mode

- Output uses `output.mode = "paste"`, `paste_keys = "auto"`, `restore_clipboard = true`: one paste (`Ctrl+V`, terminals `Ctrl+Shift+V`), never Enter, original clipboard restored.
- This avoids the `wtype` 0.4/Chrome F1 keycode 59 bug and first-character drops. With no focused window, `justsay-postprocess` copies the text to the clipboard and shows a notification.
- Verify with `codex-dictation doctor`; bridge logs: `journalctl --user -u justsay-asr -n 10 -o cat`.

## Longer recordings

Voxtype's `[audio] max_duration_secs` defaults to 60. Raise it in `~/.config/voxtype/config.toml` (e.g. `300`) and restart: `systemctl --user restart voxtype.service`.

See [Configuration](CONFIGURATION.md) and [Troubleshooting](TROUBLESHOOTING.md).
