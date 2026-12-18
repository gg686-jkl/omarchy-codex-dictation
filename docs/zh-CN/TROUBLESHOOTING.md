# 排查与安全

## 安全特性

- **单会话互斥：** 用 `flock` 串行化按键；录音或转写期间再次按键会被忽略。
- **终端安全输出：** 强制压平为单行，剥离换行、控制字符、ANSI/OSC 转义和双向控制符；绝不模拟回车。
- **无聚焦保护：** 没有聚焦窗口时，文字写入剪贴板并弹窗提示，不盲打。
- **明确报错：** 桥接或上游失败时不插入任何内容并弹窗通知；不会静默回退到本地或付费 ASR。不保存录音或转写文本。

## 常见问题

| 现象 | 解决方法 |
|---|---|
| 提示 "login expired" | 运行 `codex login` |
| 提示 "cloud bridge is not running" | 运行 `codex-dictation install`，或执行 `systemctl --user reset-failed justsay-asr && systemctl --user start justsay-asr`；然后运行 `codex-dictation doctor` |
| 没有输入，文字在剪贴板里 | 没有聚焦输入窗口；点进输入框粘贴即可 |
| Chrome 跳到 `support.google.com/chrome` / 长文本被截断 | 运行 `codex-dictation install`，确认 `output.mode = "paste"` |
| 丢词 / 中英混合识别差 | 运行 `codex-dictation install`；会恢复 `audio.sample_rate = 16000`、移除旧 WebRTC 配置和 `PIPEWIRE_NODE`，并切换到粘贴模式 |
| Caps Lock 会切换大写 | 检查 `codex-dictation doctor`；若 `~/.config/hypr/input.lua` 覆盖了 `kb_options`，加入 `caps:none` 后运行 `hyprctl reload` |
| 快捷键无效或重复 | 运行 `codex-dictation shortcuts show` 和 `codex-dictation shortcuts apply`，检查 `hyprctl configerrors` |
| `shortcuts.json` 无效 | 修复该文件，或运行 `codex-dictation shortcuts reset` |

## 诊断

```bash
codex-dictation status
codex-dictation health --json
codex-dictation doctor
codex-dictation shortcuts show
journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50
```

`doctor` 会检查 Voxtype 模式、采样率（16000）、粘贴模式、快捷键钩子、Caps Lock 状态、桥接身份、auto-submit、密钥权限、本地密钥一致性和回环鉴权。失败行为见[架构](ARCHITECTURE.md)。

## 清理闲置本地 Whisper 模型（可选）

```bash
codex-dictation cleanup            # 预览：列出精确文件和大小
codex-dictation cleanup --apply    # 仅删除 ~/.local/share/voxtype/models/ggml-*.bin
```

只有在云端模式已激活且健康时才允许执行，不会触碰 Voxtype 配置、其他模型、缓存或 `~/.codex/`。以后需要离线听写可运行 `voxtype setup --download` 重新下载。
