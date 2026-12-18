# Development and tests

```bash
tests/run.sh                         # offline: editor, sanitizer, adapter, shortcuts, bridge, manifest
tests/e2e.sh clip.wav "expected"     # live: virtual mic -> Voxtype -> cloud -> foot+nvim window
tests/e2e-terminal.sh clip.wav       # live: terminal receives text, never Enter
```

`run.sh` uses isolated config and never touches your home, services or network. Live tests open a scratch `foot` window (with `nvim` for `e2e.sh`) and abort if focus moves; they need a real Omarchy session with Hyprland, PipeWire and a working cloud bridge.

See [Architecture](ARCHITECTURE.md) and [Third-party components](../THIRD_PARTY.md).
