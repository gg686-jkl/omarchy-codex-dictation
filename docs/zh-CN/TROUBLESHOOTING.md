# 排查与安全

## 安全特性

- **单会话互斥**：转写进行中再次按键不会触发第二段录音，杜绝重复输入。
- **终端防误执行**：输出强制压平为单行，剥离换行、控制字符、ANSI/OSC 转义序列与双向文本控制符，且绝不模拟回车；在终端里语音输入不会意外执行命令。
- **无聚焦窗口保护**：没有聚焦的输入窗口时，文字自动写入剪贴板并弹窗提示，不盲打。
- **录音前预检**：开麦前自动检查本地桥接、Codex 登录态（缺失/过期）和基础网络连通性，避免白说一段话。
- **明确报错、绝不静默降级**：桥接崩溃、超时、限流或上游报错时不会插入任何内容，并发送桌面通知说明原因；systemd 会自动拉起崩溃的本地桥接。Codex Dictation 绝不会静默回退到本地模型或付费 API。
- **无持久化录音/文本**：音频仅在内存中处理；Codex Dictation 和桥接都不会持久保存录音或转写记录。

## 常见问题

| 现象 | 解决方法 |
|---|---|
| 提示 "login expired" | 运行 `codex login`（或打开一次 Codex 刷新登录） |
| 提示 "cloud bridge is not running" | 运行 `codex-dictation install` 修复服务单元，或执行 `systemctl --user reset-failed justsay-asr && systemctl --user start justsay-asr`，再执行 `codex-dictation doctor` |
| 没有打字，文字在剪贴板里 | 当前没有聚焦输入窗口；点进输入框粘贴即可 |
| 仅部分应用能输入 | 确认 `output.mode = "paste"`（运行 `codex-dictation install`）；粘贴模式可在 Chrome/终端中稳定工作，避免 `wtype` 逐字符输入问题 |
| Chrome 跳转到 `support.google.com/chrome` / 长文本只插入一半 | `wtype` 0.4 会把长混合文本映射到 keycode 59（F1）。运行 `codex-dictation install` 切换到粘贴模式。 |
| 丢词 / 中英混合识别差 | 运行 `codex-dictation install`；它会恢复 `audio.sample_rate = 16000`，移除旧版 WebRTC 干净麦克风配置和 `PIPEWIRE_NODE` 覆盖，并切换到粘贴模式。见[音频](AUDIO.md)。 |
| Caps Lock 会切换大写 | 确认 `codex-dictation doctor` 报告 `caps:none`；若 `~/.config/hypr/input.lua` 覆盖了 `kb_options`，请在该行加入 `caps:none` 并运行 `hyprctl reload` |
| 快捷键无效或重复 | 运行 `codex-dictation shortcuts show` 和 `codex-dictation shortcuts apply`，并检查 `hyprctl configerrors` |
| `shortcuts.json` 无效 | 修复该文件，或运行 `codex-dictation shortcuts reset` |

## 诊断与日志

```bash
codex-dictation status
codex-dictation health --json
codex-dictation doctor
codex-dictation shortcuts show
journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50
```

`codex-dictation doctor` 会检查 Voxtype 模式、音频采样率（16000）、粘贴输出模式、快捷键钩子、Caps Lock 状态、桥接身份、auto-submit、密钥文件权限、本地密钥一致性和回环鉴权。更多失败场景见[架构](ARCHITECTURE.md)。

## 清理闲置本地 Whisper 模型（可选）

确认云端听写正常工作后，Voxtype 之前下载的本地 Whisper 模型就不再需要：

```bash
codex-dictation cleanup            # 预览：列出精确文件路径、大小与预计释放空间
codex-dictation cleanup --apply    # 仅删除 ~/.local/share/voxtype/models/ggml-*.bin
```

该命令仅在云端模式激活且健康时才允许执行，不会触碰 Voxtype 配置、其他引擎模型、共享缓存或 `~/.codex/`。若日后需要恢复离线识别，运行 `voxtype setup --download` 重新下载模型。
