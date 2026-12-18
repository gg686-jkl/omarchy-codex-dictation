# Architecture

All local components bind to loopback only. No local ASR model, GPU or `ffmpeg` is used.

## System overview

```mermaid
flowchart LR
  U["User keys<br/>Right Alt / Caps Lock / Alt+Space"] --> H["shortcuts.lua<br/>~/.config/justsay"]
  H --> A["Adapter<br/>flock + preflight"]
  A -->|"record start / stop"| V["Voxtype<br/>OSD, WAV, output"]
  M["Microphone<br/>16 kHz"] --> V
  A -->|"GET /healthz<br/>prewarm TLS"| B["Local bridge<br/>127.0.0.1:8788"]
  V -->|"WAV + local key<br/>/v1/audio/transcriptions"| B
  B -->|"HTTPS keep-alive<br/>Codex login"| C["ChatGPT transcribe"]
  C -->|"transcript"| B
  B --> V
  V --> P["justsay-postprocess<br/>sanitize / dictionary / focus"]
  P -->|"focused window"| O["Active app<br/>paste mode"]
  P -.->|"no focus"| K["Clipboard + notification"]
  W["justsay-watch.service"] -.->|"Voxtype error logs"| N["Notification"]
```

## Dictation sequence

```mermaid
sequenceDiagram
  actor U as User
  participant A as Adapter
  participant B as Bridge
  participant V as Voxtype
  participant C as ChatGPT
  participant P as Post-process
  participant App as Active app

  U->>A: hold or toggle key
  A->>B: preflight GET /healthz (prewarm TLS)
  A->>V: record start
  V-->>V: capture 16 kHz WAV
  U->>A: release or toggle stop
  A->>V: record stop
  V->>B: POST WAV + local key
  B->>C: forward WAV (Codex headers)
  C-->>B: transcript
  B-->>V: transcript
  V->>P: stdin
  P-->>V: sanitized single line
  alt focused window
    V->>App: paste Ctrl+V (terminal Ctrl+Shift+V)
  else no focused window
    P->>App: clipboard + notification
  end
```

## Failure handling

```mermaid
flowchart TD
  PRE{"Preflight OK?"} -->|"no: bridge down / login / offline"| STOP["Record nothing + notify"]
  PRE -->|"yes"| TX["Cloud transcription"]
  TX -->|"401/403/429/5xx, timeout or offline"| FAIL["Nothing inserted + notify"]
  TX -->|"key during transcription"| IGN["Ignore + notify"]
  TX -->|"200 transcript"| EMPTY{"Empty after sanitizing?"}
  EMPTY -->|"yes"| NONE["Nothing inserted"]
  EMPTY -->|"no"| FOCUS{"Focused window?"}
  FOCUS -->|"yes"| PASTE["Paste once + restore clipboard"]
  FOCUS -->|"no"| CLIP["Clipboard + notify"]
```

## Key constraints

- **Cloud only:** ChatGPT transcribe via your Codex login; no local model, GPU, `ffmpeg` or paid API fallback.
- **Audio:** raw default microphone at 16 kHz; no WebRTC clean-mic filter; bridge forwards Voxtype's WAV unchanged.
- **Output:** sanitized single line, paste mode for Chrome/terminals, clipboard restored, never auto-submit.
- **Privacy & concurrency:** keys never appear in argv; bridge logs metadata only; no recordings or transcripts stored; `flock` keeps one session at a time.
