# 音频与麦克风

Codex Dictation 不使用本地 ASR，也不需要 GPU。Voxtype 负责录音、OSD 和输出；适配器触发它，本地桥接上传录音 WAV。

## 音频链路

- Voxtype 从其配置的输入源录音（默认是系统默认麦克风），并发送 16 kHz 单声道 remote WAV。请保持 `audio.sample_rate = 16000`：在 Voxtype 1.3.2 上，改成 48000 等更高采样率会导致上传的 WAV 慢 3 倍、识别失败。
- 桥接校验 WAV 后，直接携带 Codex Desktop 请求头和你的登录上传到 `chatgpt.com/backend-api/transcribe`。不启动 `ffmpeg`，不做并行采集，也不使用虚拟麦克风。
- 不安装也不推荐 WebRTC 干净麦克风滤镜。旧安装可能残留 `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf` 和 `PIPEWIRE_NODE=justsay-mic-clean`；`codex-dictation install` 会把配置移到 `~/.local/state/justsay/backups/disabled-60-justsay-webrtc-mic.conf` 并移除覆盖。若旧节点仍在，重启 PipeWire：`systemctl --user restart pipewire pipewire-pulse`。
- 桥接只记录格式/时长/字节数元数据，不保存音频或转写文本。

## 粘贴模式

- 输出使用 `output.mode = "paste"`、`paste_keys = "auto"`、`restore_clipboard = true`：发送一次粘贴（普通应用 `Ctrl+V`，终端 `Ctrl+Shift+V`），绝不按回车，并恢复原剪贴板。
- 这样可避开 `wtype` 0.4/Chrome 的 F1（keycode 59）跳转和开头字符丢失。没有聚焦窗口时，`justsay-postprocess` 把文字写入剪贴板并弹窗提示。
- 用 `codex-dictation doctor` 检查；桥接日志：`journalctl --user -u justsay-asr -n 10 -o cat`。

## 更长的单次录音

Voxtype 的 `[audio] max_duration_secs` 默认 60 秒。可在 `~/.config/voxtype/config.toml` 调大（例如 `300`）并重启：`systemctl --user restart voxtype.service`。

相关文档：[配置](CONFIGURATION.md)、[排查](TROUBLESHOOTING.md)。
