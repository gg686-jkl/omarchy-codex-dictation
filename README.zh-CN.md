# Codex Dictation

[English](README.md) · **中文**

**面向 [Omarchy](https://omarchy.org) 的全应用 GPT 语音输入工具，复用你的 ChatGPT/Codex 订阅。** 在浏览器、终端、编辑器、聊天窗口等任何能打字的地方，按住快捷键说话，松开后文字直接出现在光标处。无需本地模型、GPU 或 OpenAI API Key。

| 一眼看懂 | |
|---|---|
| **用在哪** | Omarchy 里的任何应用，文字输入到当前光标 |
| **怎么转写** | 通过 Codex Desktop 协议使用 ChatGPT/Codex 云端转写 |
| **需要什么** | Omarchy 4.x、Voxtype、已登录的 Codex CLI |
| **不需要什么** | 本地 Whisper/ASR、GPU、付费 API Key |

## 环境要求

- **Omarchy 4.x**（Arch Linux / Hyprland / Wayland）
- 已安装并运行 **Voxtype**：*Install › AI › Dictation › Voxtype*；用 `systemctl --user is-active voxtype` 检查
- **Codex CLI 已登录 ChatGPT**：运行一次 `codex login`；使用现有的 ChatGPT 订阅登录（`~/.codex/auth.json`），不需要 OpenAI API Key
- **`jq`、`curl`、`python3`**：Omarchy 默认自带（不再需要 `ffmpeg` 或 `parec`）
- 需要能访问 ChatGPT 的网络；不会安装或启动任何本地 ASR 模型，也不使用 GPU

## 安装

以 Omarchy 插件方式安装（插件 id 为兼容旧安装保留 `justsay`）：

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay        # 可选：启用顶栏状态图标
```

或从 Git 克隆安装：

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

## 使用

- 在任意应用中按住 **Right Alt** 说话，松开即输入；也可以按 **Alt+Space** 切换听写。
- 想用 Caps Lock 或其他按键：`codex-dictation shortcuts preset capslock`，或运行 `codex-dictation shortcuts`（支持鼠标侧键、F 键和 Hyprland 组合键）。
- 自检：`codex-dictation doctor`。取消当前录音：`codex-dictation cancel`。
- 输出会压成单行且绝不按回车。Voxtype 使用**粘贴模式**插入（普通应用 `Ctrl+V`，终端 `Ctrl+Shift+V`），避开 `wtype`/Chrome 的 F1 跳转和开头字符丢失问题；原剪贴板会在后台恢复。没有聚焦输入窗口时，文字保留在剪贴板并弹窗提示。

## 文档

- [安装、更新与卸载](docs/zh-CN/INSTALL.md)
- [配置与快捷键](docs/zh-CN/CONFIGURATION.md)
- [音频与麦克风](docs/zh-CN/AUDIO.md)
- [排查与安全](docs/zh-CN/TROUBLESHOOTING.md)
- [开发与测试](docs/zh-CN/DEVELOPMENT.md)
- [架构](docs/zh-CN/ARCHITECTURE.md)
- [第三方组件](docs/zh-CN/THIRD_PARTY.md)

云端转写使用非官方 ChatGPT 接口，可能随时变更或限流；详见[安装文档](docs/zh-CN/INSTALL.md)。

## 许可证

MIT。Codex Dictation 与 OpenAI、Omarchy/37signals 及 Voxtype 均无隶属关系。
