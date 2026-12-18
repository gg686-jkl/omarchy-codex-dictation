# 音频与麦克风

Codex Dictation 不使用本地 ASR，也不需要 GPU。Voxtype 负责录音状态、OSD 和文本输入，Codex Dictation 适配器负责采集用于云端转写的音频。

## 音频如何进入云端

- Voxtype 的 remote-WAV 路径固定输出 16 kHz WAV。为了对齐 Codex Desktop，Codex Dictation 适配器在 Voxtype 录音期间还会以 **48 kHz 单声道** 并行采集干净麦克风（`parec`，写入 `$XDG_RUNTIME_DIR/justsay/` 下的内存临时文件）。
- 桥接只消费一次该临时文件，用 `ffmpeg` 转码为 **48 kHz 单声道 WebM/Opus**（`libopus`，64 kbit/s），再携带 Codex Desktop 请求头和你的 Codex 登录上传到 `chatgpt.com/backend-api/transcribe`。
- 如果并行采集不可用（缺少 `parec`、`PIPEWIRE_NODE` 无效或采集为空），桥接会回退到 Voxtype 的 16 kHz WAV，确保听写仍可用。桥接日志只记录格式、时长、字节数等元数据，从不记录音频或转写文本。
- 音频只在内存和短生命周期的内存临时文件中处理；Codex Dictation 和桥接都不会在持久磁盘上保存录音或转写记录。

检查音频链路：

```bash
codex-dictation doctor
journalctl --user -u justsay-asr -n 10 -o cat
```

`codex-dictation doctor` 会检查 `parec` 以及配置的 `PIPEWIRE_NODE` 是否存在；节点不存在时会警告将回退到 16 kHz。

## 可选：WebRTC 干净麦克风

浏览器和桌面聊天软件默认对麦克风启用 WebRTC 高通滤波、降噪和自动增益，而 Voxtype 直接采集原始 PCM。如果笔记本内置麦底噪偏大，或从睡眠唤醒时存在直流爆音，可以添加一个专用的 PipeWire WebRTC 虚拟输入源，例如放到 `~/.config/pipewire/pipewire.conf.d/60-justsay-webrtc-mic.conf`：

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

然后仅将 Voxtype / Codex Dictation 路由到该输入源（避免浏览器和聊天软件做二次 WebRTC 处理）：在 `~/.config/justsay/server.env` 追加 `PIPEWIRE_NODE=justsay-mic-clean`，并重启 PipeWire 与 Voxtype：

```bash
systemctl --user restart pipewire pipewire-pulse wireplumber voxtype.service
```

如果没有设置 `PIPEWIRE_NODE`，适配器和 Voxtype 会使用系统默认输入源（并行采集仍请求 48 kHz）。

## 更长的单次录音

Voxtype 的 `[audio] max_duration_secs` 默认是 60 秒。如需更长的单次口述，可在 `~/.config/voxtype/config.toml` 中调大（例如 `300`）并重启 `voxtype.service`：

```bash
systemctl --user restart voxtype.service
```

相关文档：[配置](CONFIGURATION.md)、[排查](TROUBLESHOOTING.md)。
