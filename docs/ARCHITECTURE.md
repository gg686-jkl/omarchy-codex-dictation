# Architecture

At-a-glance diagrams of Codex Dictation. Local components listen only on loopback; transcription runs in the cloud; no local ASR model, GPU or `ffmpeg` is involved.

## System overview

```mermaid
flowchart LR
  subgraph USER["User"]
    KEY["Hold Right Alt / Caps Lock<br/>or Alt+Space toggle"]
    APP["Focused application<br/>browser, terminal, editor, chat"]
  end

  subgraph LOCAL["Local machine (Omarchy / Hyprland)"]
    HOOK["shortcuts.lua<br/>generated from ~/.config/justsay/shortcuts.json"]
    ADAPT["omarchy-dictation-justsay<br/>flock + preflight + start/stop"]
    VOX["Voxtype daemon<br/>record, OSD, remote WAV, output"]
    MIC["Microphone input<br/>16 kHz mono capture"]
    POST["justsay-postprocess<br/>sanitize, dictionary, OpenCC, focus check"]
    BRIDGE["justsay-codex-bridge<br/>127.0.0.1:8788, local Bearer auth"]
    WATCH["justsay-watch.service<br/>error notifications"]
  end

  subgraph CLOUD["Cloud"]
    API["chatgpt.com/backend-api/transcribe<br/>Codex Desktop protocol"]
  end

  KEY --> HOOK --> ADAPT
  ADAPT -->|"preflight + GET /healthz<br/>(prewarms TLS)"| BRIDGE
  ADAPT -->|"record start / stop"| VOX
  MIC -->|"sample_rate = 16000"| VOX
  VOX -->|"POST /v1/audio/transcriptions<br/>WAV + local key"| BRIDGE
  BRIDGE -->|"HTTPS keep-alive TLS<br/>Codex login headers"| API
  API -->|"transcript"| BRIDGE
  BRIDGE --> VOX
  VOX -->|"stdin"| POST
  POST -->|"focused window"| APP
  POST -.->|"no focused window"| CLIP["Clipboard + notification"]
  WATCH -.->|"journal: Transcription failed"| NOTE["Desktop notification"]
```

## A single dictation

```mermaid
sequenceDiagram
  autonumber
  actor U as User
  participant A as Adapter
  participant H as Health / preflight
  participant B as Local bridge
  participant V as Voxtype
  participant C as ChatGPT transcribe
  participant P as Post-process
  participant W as Target window

  U->>A: hold or toggle dictation key
  A->>H: preflight --notify
  H->>B: GET /healthz
  B-->>H: ready + prewarm upstream TLS
  H-->>A: ok
  A->>V: record start
  V-->>V: capture 16 kHz mono WAV
  U->>A: release or toggle stop
  A->>V: record stop
  V->>B: POST /v1/audio/transcriptions (WAV)
  B->>C: forward WAV with Codex headers
  C-->>B: transcript
  B-->>V: transcript
  V->>P: stdin
  P-->>V: sanitized single line
  alt focused input window
    V->>W: paste (Ctrl+V, terminal: Ctrl+Shift+V)
    Note over V,W: original clipboard restored
  else no focused window
    P->>W: wl-copy to clipboard + notification
    P-->>V: empty output, nothing typed
  end
```

## Installed footprint

```mermaid
flowchart TB
  INSTALL["codex-dictation install<br/>idempotent, no sudo"]

  subgraph BIN["~/.local/bin"]
    CMD["codex-dictation + justsay<br/>omarchy-dictation-justsay"]
  end

  subgraph APP["~/.local/share/justsay"]
    FILES["bin/: CLI, adapter, bridge, post-process, shortcuts<br/>systemd/ and menu/ templates"]
  end

  subgraph CONFIG["~/.config"]
    JUSTSAY["justsay/<br/>server.env (0600), shortcuts.json/lua<br/>optional dictionary.json"]
    VOXCFG["voxtype/config.toml<br/>remote mode, 16 kHz, paste, post-process<br/>original values saved in state.json"]
    SYSTEMD["systemd/user/<br/>justsay-asr.service<br/>justsay-watch.service<br/>voxtype.service.d/justsay.conf"]
    OMARCHY["omarchy/<br/>menu rows + default backend justsay<br/>optional plugin justsay (Widget.qml)"]
  end

  subgraph STATE["~/.local/state/justsay"]
    ST["state.json<br/>backups/ (including legacy WebRTC config)<br/>reports/ (cleanup reports)"]
  end

  INSTALL --> CMD
  INSTALL --> FILES
  INSTALL --> JUSTSAY
  INSTALL --> VOXCFG
  INSTALL --> SYSTEMD
  INSTALL --> OMARCHY
  INSTALL -.-> ST
  CMD --> FILES
  SYSTEMD -->|EnvironmentFile| JUSTSAY
  SYSTEMD -->|drop-in| VOXCFG
```

## Failure paths

```mermaid
flowchart TD
  START(["Dictation triggered"]) --> PRE{"Preflight ready?<br/>Voxtype + bridge + login + network"}
  PRE -->|"no: local bridge down"| PREF["Record nothing<br/>notification explains why"]
  PRE -->|"no: login expired or missing"| AUTHF["Ask user to run codex login<br/>record nothing"]
  PRE -->|"no: offline"| NETF["Record nothing<br/>no silent fallback"]
  PRE -->|"yes"| REC["Record 16 kHz mono WAV"]
  REC -->|duplicate key while recording| IGN["Ignore repeated key-down"]
  REC -->|bridge dies mid-recording| BF["Connection refused<br/>nothing inserted; watch notifies"]
  REC -->|stop| TX{"Bridge upload"}
  TX -->|key pressed while transcribing| TF["Ignore + notification"]
  TX -->|"upstream 401/403"| UF["Nothing inserted<br/>notification: login expired/rejected"]
  TX -->|"local key mismatch or missing"| KF["Bridge returns 401<br/>nothing inserted; doctor flags key file/keys"]
  TX -->|"429, 5xx, timeout or offline"| EF["Bridge returns 502/error<br/>nothing inserted + notification"]
  TX -->|"200 transcript"| EMPTY{"Text after sanitizing empty?"}
  EMPTY -->|"yes"| NF["Nothing inserted<br/>no-speech notification"]
  EMPTY -->|"no"| SAN["Single-line sanitize<br/>strip controls/ANSI/bidi + dictionary"]
  SAN --> FOCUS{"Focused window?"}
  FOCUS -->|"yes"| PASTE["Paste once<br/>restore clipboard"]
  FOCUS -->|"no"| CLIPF["Clipboard fallback + notification"]
```

## Design constraints

- **Cloud only:** ChatGPT transcribe via your Codex login; no local model, GPU, `ffmpeg` or paid API fallback.
- **Audio path:** raw default microphone, 16 kHz capture; no WebRTC clean-mic filter; bridge uploads Voxtype's WAV unchanged.
- **Output safety:** single-line sanitized text, paste mode for reliable Chrome/terminal insertion, clipboard restored, never auto-submit.
- **Privacy:** credentials never appear in argv; bridge logs metadata only; no recordings or transcripts stored on disk.
- **Single session:** `flock` serializes key presses; presses during recording or transcription are ignored.
