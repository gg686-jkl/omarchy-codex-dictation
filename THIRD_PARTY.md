# Third-party components

Codex Dictation contains no third-party code. It uses these projects at runtime;
nothing from them is redistributed in this repo.

| Component | License | How it's used |
|---|---|---|
| [Voxtype](https://github.com/peteonrails/voxtype) | MIT | Already installed by Omarchy. Codex Dictation only changes a few keys in `~/.config/voxtype/config.toml` and adds a systemd drop-in. |
| [Omarchy](https://github.com/basecamp/omarchy) | MIT | Host desktop. Codex Dictation uses its documented dictation-backend, backend `shortcuts.lua` hook, menu-extension and shell-plugin interfaces. |
| [ffmpeg](https://ffmpeg.org/) | LGPL/GPL (system package) | Spawned by `justsay-codex-bridge` to transcode captured audio to 48 kHz mono Opus/WebM. Not bundled. |

Codex Dictation's built-in bridge talks to `chatgpt.com/backend-api/transcribe`, the
**unofficial** endpoint the Codex desktop app uses for dictation. That service
belongs to OpenAI and falls under your ChatGPT account's terms. Codex Dictation neither
bundles nor shares any credentials.
