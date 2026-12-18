# 安装

Codex Dictation 是面向 Omarchy 的云端听写后端：复用 Voxtype 负责录音、OSD 与文本输入，复用你已有的 ChatGPT/Codex 登录完成转写。

> **注意：** 云端转写调用 `chatgpt.com/backend-api/transcribe`，这是一个**非官方、逆向得到**的接口，可能随时变更、限流或失效。它不会静默回退到本地模型或付费 API。

## 环境要求

- Omarchy 4.x，已安装 **Voxtype**（*Install › AI › Dictation › Voxtype*）
- **Codex CLI** 已登录：`codex login`（需存在 `~/.codex/auth.json`），使用 ChatGPT 订阅，不需要 API Key
- 可访问 ChatGPT 的网络；x86_64 或 aarch64 Linux，以及 `jq`、`curl`、`python3`（不需要 `ffmpeg` 或 `parec`）

## 安装

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # 可选：顶栏图标
```

或克隆后安装：`git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh`

安装脚本幂等、无需 sudo，重复运行会修复服务、菜单项和快捷键绑定。验证：

```bash
codex-dictation health          # 应输出 ok: ready
codex-dictation doctor          # 检查桥接、登录、快捷键、采样率、粘贴模式和 Voxtype 配置
codex-dictation shortcuts show
```

命令为 `codex-dictation`，保留 `justsay` 兼容别名。插件/后端 id 仍为 `justsay`，已有安装可直接升级。

## 交给 AI Agent 自动安装

将以下提示词粘贴到运行在 Omarchy 上的 Claude Code、Codex 或其他终端 Agent：

```text
在这台 Omarchy 机器上安装并配置 Codex Dictation（https://github.com/gg686-jkl/omarchy-codex-dictation）。

1. 检查 Omarchy 4.x（`omarchy-default-dictation`）、Voxtype 和 `~/.codex/auth.json`。
   如 Voxtype 未运行，执行 `systemctl --user start voxtype.service`；如未安装，请提示我从
   Omarchy 菜单 › Install › AI › Dictation › Voxtype 安装；如缺少 Omarchy 命令，请停下并告诉我。
   如缺少登录，请提示我运行 `codex login` 后等待。严禁读取、打印或复制 `~/.codex/` 或
   `~/.config/justsay/server.env`。
2. 安装：`omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes`
   （或 `omarchy plugin update justsay --yes`），然后运行 `~/.config/omarchy/plugins/justsay/install.sh`。
3. 验收：`codex-dictation health` 必须输出 `ok: ready`；如提示登录/离线问题，把输出告诉我并停下。
   运行 `codex-dictation doctor </dev/null` 并报告带 '!' 的行。失败时查看
   `journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50`，只修复安装器管理的配置，
   再运行 install.sh。
4. 询问我是否需要顶栏图标（`omarchy plugin enable justsay`）。
5. 运行 `codex-dictation shortcuts show`，让我试说一句话；如需改键，使用 `codex-dictation shortcuts`
   的 `preset`、`add`、`set`、`remove`。
6. 在我确认云端听写正常后，先展示 `codex-dictation cleanup`；征得同意后再运行 `codex-dictation cleanup --apply`。
不要使用 sudo，不要编辑 `~/.config/hypr`（即使 doctor 报告 `input.lua` 的 Caps Lock `kb_options` 警告，
也只需把警告报告给我），也不要修改无关内容。
```

## 安装脚本会改什么

- 将 Voxtype 配置、菜单扩展和默认听写后端备份到 `~/.local/state/justsay/backups/`；发现旧版 WebRTC 干净麦克风 PipeWire 配置会移到 `backups/disabled-60-justsay-webrtc-mic.conf`，并移除 `server.env` 中旧的 `PIPEWIRE_NODE` 行。
- 将 CLI、适配器、桥接、后处理脚本和快捷键管理工具安装到 `~/.local/share/justsay/`，再把命令链接到 `~/.local/bin/`；不下载第三方 ASR 二进制。
- 创建 `justsay-asr.service`（仅监听回环，本地密钥存于权限 0600 的 `server.env`）和 `justsay-watch.service`（错误通知）。桥接读取 `~/.codex/auth.json`，直接上传 Voxtype 的 WAV，并通过预热的 keep-alive TLS 调用云端接口。
- 仅修改以下 Voxtype 配置键：`whisper.mode = "remote"`、`remote_endpoint`、`language = "auto"`、`remote_send_auto_language = false`、`remote_timeout_secs = 60`、`audio.sample_rate = 16000`、`output.mode = "paste"`、`output.paste_keys = "auto"`、`output.restore_clipboard = true`、`output.fallback_to_clipboard = true`、`output.auto_submit = false`、`text.smart_auto_submit = false`，以及 `[output.post_process]`。粘贴模式避免 `wtype`/Chrome 的 F1 跳转和首字符丢失，16 kHz 保证 remote WAV 按正常速度播放。drop-in 注入本地密钥并设置 `RUST_LOG=warn`。
- 注册 Omarchy 菜单项、选择 `justsay` 为默认后端；如 `shortcuts.json` 不存在则创建并生成 `shortcuts.lua`。不会修改 `~/.config/hypr/`。

## 切回本地、回滚与卸载

- **切回本地 Voxtype：** *Setup › Defaults › Dictation › Voxtype*，或 `codex-dictation switch-to-voxtype`。
- **一键回滚：** `codex-dictation rollback` 按字节恢复备份文件，并移除 drop-in 和快捷键钩子。
- **完全卸载：** *Remove › Dictation › Codex Dictation*，或 `codex-dictation uninstall`；备份/报告、`dictionary.json` 和 `shortcuts.json` 会保留。

相关文档：[配置](CONFIGURATION.md)、[音频](AUDIO.md)、[排查](TROUBLESHOOTING.md)、[架构](ARCHITECTURE.md)。
