# Codex Dictation

**English** · [中文](README.zh-CN.md)

Cloud dictation for [Omarchy](https://omarchy.org). Hold a key and speak; the text appears at the cursor, transcribed with the ChatGPT/Codex login you already have. No local model, no GPU, no API key. Recording, OSD and text insertion are handled by Voxtype; push-to-talk and toggle keys are customizable.

## Quick start

Requires Omarchy 4.x with **Voxtype**, a ChatGPT login for Codex (`codex login`), and `ffmpeg`, `jq`, `curl`, `python3` (already shipped by Omarchy).

Install as an Omarchy plugin:

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
```

Or from a clone:

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

Then:

- Hold **Right Alt** (push-to-talk) or press **Alt+Space** (toggle).
- Use Caps Lock instead: `codex-dictation shortcuts preset capslock`; choose any key: `codex-dictation shortcuts`.
- Check the install: `codex-dictation doctor`. Cancel a recording: `codex-dictation cancel`.

## Documentation

- [Installation, update and uninstall](docs/INSTALL.md)
- [Configuration and shortcuts](docs/CONFIGURATION.md)
- [Audio and microphone](docs/AUDIO.md)
- [Troubleshooting and safety](docs/TROUBLESHOOTING.md)
- [Development and tests](docs/DEVELOPMENT.md)
- [Architecture](docs/ARCHITECTURE.md)
- [Third-party components](THIRD_PARTY.md)

Transcription uses an unofficial ChatGPT endpoint and may change or be rate-limited; see [Installation](docs/INSTALL.md#installation).

## License

MIT. Codex Dictation is not affiliated with OpenAI, Omarchy/37signals or Voxtype.
