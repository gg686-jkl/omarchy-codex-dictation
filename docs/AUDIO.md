# Audio and microphone

Codex Dictation never runs local ASR and never needs a GPU. Voxtype handles recording state, OSD and text insertion, while the Codex Dictation adapter captures the microphone for cloud transcription.

## How audio gets to the cloud

- Voxtype's remote-WAV path hardcodes 16 kHz WAV. To match Codex Desktop, the Codex Dictation adapter also records the clean microphone at **48 kHz mono** while Voxtype records (`parec`, memory-backed file in `$XDG_RUNTIME_DIR/justsay/`).
- The bridge consumes that temporary capture once, transcodes it with `ffmpeg` to **48 kHz mono Opus in WebM** (`libopus`, 64 kbit/s), then uploads it to `chatgpt.com/backend-api/transcribe` with Codex Desktop's request headers and your Codex login.
- If the parallel capture is unavailable (no `parec`, invalid `PIPEWIRE_NODE` or an empty recording), the bridge falls back to Voxtype's 16 kHz WAV so dictation still works. The bridge logs only format/duration/byte metadata, never audio or transcript text.
- Audio is handled in memory and a short-lived memory-backed runtime file; neither Codex Dictation nor the bridge stores recordings or transcripts on persistent disk.

Check the audio path:

```bash
codex-dictation doctor
journalctl --user -u justsay-asr -n 10 -o cat
```

`codex-dictation doctor` verifies `parec` and whether the configured `PIPEWIRE_NODE` exists. If the node is missing, it warns that the bridge will fall back to 16 kHz.

## Optional: WebRTC clean microphone

Browsers and desktop chat apps run WebRTC high-pass filtering, noise suppression and automatic gain control on the microphone, while Voxtype captures raw PCM. If your laptop's internal mic has a high noise floor or a wake-from-suspend DC pop, add a dedicated PipeWire WebRTC virtual source, for example `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf`:

```hocon
context.modules = [
  {
    name = libpipewire-module-echo-cancel
    args = {
      library.name = "aec/libspa-aec-webrtc"
      monitor.mode = true
      audio.rate = 48000
      audio.channels = 1
      audio.position = [ MONO ]
      aec.args = {
        webrtc.high_pass_filter = true
        webrtc.noise_suppression = true
        webrtc.gain_control = true
        webrtc.transient_suppression = false
      }
      capture.props = {
        node.name = "justsay-mic-capture"
        node.description = "Codex Dictation Mic Raw Capture"
        node.passive = true
      }
      source.props = {
        node.name = "justsay-mic-clean"
        node.description = "Codex Dictation Clean Mic (WebRTC)"
        priority.session = 100
        priority.driver = 100
      }
    }
  }
]
```

Then route **only** Voxtype/Codex Dictation to that source (avoiding double WebRTC processing in browsers or chat apps) by appending `PIPEWIRE_NODE=justsay-mic-clean` to `~/.config/justsay/server.env` and restarting PipeWire and Voxtype:

```bash
systemctl --user restart pipewire pipewire-pulse wireplumber voxtype.service
```

If `PIPEWIRE_NODE` is not set, the adapter and Voxtype use the system default source (parallel capture still requests 48 kHz).

## Longer recordings

Voxtype's `[audio] max_duration_secs` defaults to 60 seconds. To allow longer single dictations, raise it in `~/.config/voxtype/config.toml` (for example `300`) and restart `voxtype.service`:

```bash
systemctl --user restart voxtype.service
```

See [Configuration](CONFIGURATION.md) and [Troubleshooting](TROUBLESHOOTING.md).
