# Development and tests

```bash
tests/run.sh                         # offline suite (editors, sanitizer, adapter, shortcuts, bridge, manifest)
tests/e2e.sh clip.wav "expected"     # live: virtual mic -> Voxtype -> cloud -> scratch foot+nvim window
tests/e2e-terminal.sh clip.wav       # live: verifies a terminal never receives Enter
```

The live tests open their own `foot` window (with `nvim` for `tests/e2e.sh`) and abort if focus moves away, so they never type into your apps. They require a real Omarchy session with Hyprland, PipeWire and a working cloud bridge.

The offline suite never touches the real home directory, services or network; shortcut configuration is tested in an isolated `XDG_CONFIG_HOME`.

See [Architecture](ARCHITECTURE.md) and [Third-party components](../THIRD_PARTY.md).
