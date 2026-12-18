# 音频与麦克风

Codex Dictation 不使用本地 ASR，也不需要 GPU。Voxtype 负责录音状态、OSD 和文本输出；Codex Dictation 适配器触发 Voxtype，本地桥接把完整 WAV 上传到云端转写。

## 音频如何进入云端

- Voxtype 从其配置的输入源（默认是系统默认麦克风，若你改过 Voxtype 的音频设备则以配置为准）录音，并把标准的 remote-WAV（16 kHz 单声道）发送给本地桥接。请保持 `audio.sample_rate = 16000`（Voxtype 默认值）：在 Voxtype 1.3.2 中，把采集率设得更高（例如 48000）会让生成的 WAV 以错误速度播放（慢 3 倍），导致识别失败。
- 桥接校验 WAV 元数据后，直接携带 Codex Desktop 请求头和你的 Codex 登录上传到 `chatgpt.com/backend-api/transcribe`。不再启动 `ffmpeg`，不做并行采集，也不使用虚拟麦克风。
- 不再安装或推荐 PipeWire/WebRTC 干净麦克风滤镜。旧版本曾提供可选的 `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf` 和 `PIPEWIRE_NODE=justsay-mic-clean`；该滤镜的高通、降噪、自动增益和回声消除会吞掉句首，并让中英混合识别变差。运行 `codex-dictation install` 会停用这份旧配置（移到 `~/.local/state/justsay/backups/disabled-60-justsay-webrtc-mic.conf`）并移除该覆盖，恢复到原始默认麦克风路径。如果旧的虚拟节点仍在列表中，重启 PipeWire：`systemctl --user restart pipewire pipewire-pulse`。
- 桥接只记录格式、时长、字节数等元数据，从不记录音频或转写文本。音频只在内存中处理，不写入持久磁盘。

检查音频链路：

```bash
codex-dictation doctor
journalctl --user -u justsay-asr -n 10 -o cat
```

## 文本插入与 Chrome

Codex Dictation 让 Voxtype 使用 **粘贴模式**（`output.mode = "paste"`、`paste_keys = "auto"`、`restore_clipboard = true`），而不是逐字符的 `type` 模式：

- 粘贴模式把转写文本复制到剪贴板，然后发送一次粘贴快捷键：普通应用用 `Ctrl+V`，终端用 `Ctrl+Shift+V`。不会按回车。
- 这可以避开 `wtype` 0.4 在 Wayland Chromium 上的已知问题：长文本包含大量不同字符时，`wtype` 会把字符依次映射到递增的 keycode，其中一个可能落到 keycode 59（F1），导致 Chrome 打开 `https://support.google.com/chrome` 并丢掉后面的文字。同时也能避免虚拟键盘 keymap 重载时开头字符被吞。
- 原来的剪贴板内容会在粘贴后于后台恢复。如果没有聚焦输入窗口，`justsay-postprocess` 仍使用原有的剪贴板回退并弹窗提示。

可以用下面的命令确认：

```bash
codex-dictation doctor
```

## 更长的单次录音

Voxtype 的 `[audio] max_duration_secs` 默认是 60 秒。如需更长的单次口述，可在 `~/.config/voxtype/config.toml` 中调大（例如 `300`）并重启 `voxtype.service`：

```bash
systemctl --user restart voxtype.service
```

相关文档：[配置](CONFIGURATION.md)、[排查](TROUBLESHOOTING.md)。
