# Third-party components

Codex Dictation bundles no third-party code; it uses these projects at runtime:

| Component | License | Use |
|---|---|---|
| [Voxtype](https://github.com/peteonrails/voxtype) | MIT | Installed by Omarchy. Codex Dictation uses its remote Whisper mode, status/WAV output and paste-mode insertion, changes a few config keys and adds a systemd drop-in. |
| [Omarchy](https://github.com/basecamp/omarchy) | MIT | Host desktop; dictation-backend hook, menu extension and shell-plugin interfaces. |

The built-in bridge calls `chatgpt.com/backend-api/transcribe`, an **unofficial** endpoint used by Codex Desktop. It belongs to OpenAI and is governed by your ChatGPT account terms. No credentials are bundled or shared.
