# 安装

Codex Dictation 是面向 [Omarchy](https://omarchy.org) 的云端听写后端：复用 Voxtype 负责录音、OSD 与文本输入，复用你已有的 ChatGPT / Codex 登录完成转写。

> **注意：** 云端转写直接调用 `chatgpt.com/backend-api/transcribe`，这是一个**非官方、逆向得到**的 ChatGPT 接口。它可能随时变更、限流或失效，使用受你的 ChatGPT 账号条款约束。Codex Dictation 不会静默回退到本地模型或付费 API。

## 环境要求

- Omarchy 4.x，已安装 **Voxtype**（*Install › AI › Dictation › Voxtype*）
- 已安装 **Codex CLI** 并登录 ChatGPT（`codex login`，确保 `~/.codex/auth.json` 存在）。使用你的 ChatGPT 订阅登录，不需要 OpenAI API Key。
- 可访问 ChatGPT 的网络。
- x86_64 或 aarch64 Linux，以及 `jq`、`curl`、`python3`（Omarchy 默认自带；不再需要 `ffmpeg` 或 `parec`）

## 安装

以 Omarchy 插件方式安装（推荐）：

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # 可选：启用顶栏状态图标
```

或从 Git 克隆安装：

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

安装脚本完全幂等且无需 root：重复运行会修复配置，不会产生重复的服务、菜单项或快捷键绑定。

安装后验证：

```bash
codex-dictation health          # 应输出 ok: ready
codex-dictation doctor          # 检查桥接、登录、快捷键、音频采样率、粘贴模式和 Voxtype 配置
codex-dictation shortcuts show  # 查看当前说话/切换按键
```

命令行安装为 `codex-dictation`，同时保留 `justsay` 作为兼容别名。Omarchy 插件和后端 id 仍为 `justsay`，因此已有安装可以直接原地升级。

## 交给 AI Agent 自动安装

将以下提示词粘贴到运行在 Omarchy 机器上的 Claude Code、Codex 或其他终端 Agent：

```text
请在这台 Omarchy 机器上安装并配置 Codex Dictation 云端语音输入（https://github.com/gg686-jkl/omarchy-codex-dictation）。

1. 检查前置条件：Omarchy 4.x（存在 `omarchy-default-dictation`）、已安装 Voxtype、已登录 Codex（`~/.codex/auth.json` 存在）。
   如果缺少 `omarchy-default-dictation`，请停下并告诉我当前不是受支持的 Omarchy 4.x 环境。
   如 Voxtype 已安装但未运行，运行 `systemctl --user start voxtype.service`；如未安装，请提示我先在
   Omarchy 菜单 › Install › AI › Dictation › Voxtype 安装。如缺少登录，请提示我运行 `codex login` 后暂停等待。
   严禁读取、打印或复制 `~/.codex/` 或 `~/.config/justsay/server.env` 的内容。
2. 安装：执行 `omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes`
   （若已存在则执行 `omarchy plugin update justsay --yes`），然后运行
   `~/.config/omarchy/plugins/justsay/install.sh`。
3. 验收：运行 `codex-dictation health` 确认输出 `ok: ready`；如果提示登录或离线问题，把原始输出告诉我并停下。
   否则运行 `codex-dictation doctor </dev/null` 并报告任何带 '!' 的异常行。若有失败，查看
   `journalctl --user -u justsay-asr -u justsay-watch -u voxtype -n 50`，修复安装器管理范围内的配置后
   重新运行 install.sh（脚本幂等）。
4. 询问我是否需要启用顶栏图标（`omarchy plugin enable justsay`）。
5. 先运行 `codex-dictation shortcuts show`，再让我使用已配置的听写快捷键试说一句话并确认文字正确输入；
   如我想换键位，运行 `codex-dictation shortcuts preset capslock` 或用
   `codex-dictation shortcuts add/set/remove` 自定义。
6. 在我确认云端听写正常工作后，先展示 `codex-dictation cleanup`（仅预览），征得同意后再运行
   `codex-dictation cleanup --apply` 清理闲置的本地 Whisper 模型。
不要使用 sudo，不要直接编辑 ~/.config/hypr 里的快捷键或输入配置（快捷键统一通过
`codex-dictation shortcuts` 管理），也不要修改无关文件或设置。若 `codex-dictation doctor` 因为
`~/.config/hypr/input.lua` 而警告 Caps Lock `kb_options`，不要编辑该文件，把警告报告给我即可。
```

## 安装脚本会改什么

1. 将 `~/.config/voxtype/config.toml`、Omarchy 菜单扩展文件和默认听写后端备份到 `~/.local/state/justsay/backups/`。如果发现旧版 WebRTC 干净麦克风 PipeWire 配置，会移到 `backups/disabled-60-justsay-webrtc-mic.conf`，并移除 `~/.config/justsay/server.env` 中旧的 `PIPEWIRE_NODE` 行。
2. 将 Codex Dictation 的 CLI、适配器、Python 桥接、后处理脚本和快捷键管理工具安装到 `~/.local/share/justsay/`，再把命令链接到 `~/.local/bin/`；不再下载第三方 ASR 二进制。
3. 创建用户级 `justsay-asr.service`（仅监听 `127.0.0.1`，本地密钥存于权限 `0600` 的 `~/.config/justsay/server.env`）和 `justsay-watch.service`（把转写错误转成桌面通知）。桥接读取 `~/.codex/auth.json`，直接上传 Voxtype 的标准 remote WAV，并通过预热的 keep-alive TLS 连接按 Codex Desktop 请求协议调用云端接口。
4. 仅修改以下 Voxtype 配置键：`whisper.mode = "remote"`、`remote_endpoint`、`language = "auto"`、`remote_send_auto_language = false`、`remote_timeout_secs = 60`、`audio.sample_rate = 16000`、`output.mode = "paste"`、`output.paste_keys = "auto"`、`output.restore_clipboard = true`、`output.fallback_to_clipboard = true`、`output.auto_submit = false`、`text.smart_auto_submit = false`，以及 `[output.post_process]`。粘贴模式可避开 `wtype`/Chrome 的 F1 跳转和首字符丢失问题，16 kHz 采集率则保证 Voxtype 的 remote WAV 按正常速度上传。systemd drop-in 注入本地密钥并设置 `RUST_LOG=warn`，避免转写文本进入系统日志。
5. 注册 Omarchy 菜单项并将 `justsay` 设为默认听写后端（内部后端/插件 id 保持不变以兼容旧安装）。
6. 如 `~/.config/justsay/shortcuts.json` 不存在则创建默认配置，并生成 `~/.config/justsay/shortcuts.lua`（Omarchy 听写后端钩子）。**不会修改** `~/.config/hypr/` 下的任何文件。

## 切回本地、回滚与卸载

- **切回本地 Voxtype**：*Setup › Defaults › Dictation › Voxtype*，或运行 `codex-dictation switch-to-voxtype`（精准还原 Codex Dictation 改过的 Voxtype 配置键）。
- **一键回滚**：`codex-dictation rollback` 按字节恢复首次安装前的备份文件，并移除 drop-in 和生成的快捷键钩子。
- **完全卸载**：*Remove › Dictation › Codex Dictation*，或运行 `codex-dictation uninstall`。会移除 systemd 服务、drop-in、密钥文件、菜单项、命令和生成的快捷键钩子，并将默认听写后端切回 Voxtype；`~/.local/state/justsay/` 下的备份报告、`dictionary.json` 和 `shortcuts.json` 会保留。

相关文档：[配置](CONFIGURATION.md)、[音频](AUDIO.md)、[排查](TROUBLESHOOTING.md)、[架构](ARCHITECTURE.md)。
