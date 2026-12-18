# Codex Dictation

[English](README.md) · **中文**

**面向 [Omarchy](https://omarchy.org) 的全应用语音输入，复用你的 ChatGPT/Codex 订阅。** 在任意应用按住快捷键说话，松开后文字直接出现在光标处。不需要本地模型、GPU、`ffmpeg` 或 OpenAI API Key。

> **真实环境实测：** 31 秒中英混合语音转写 2.7 秒；7.4 秒短句转写 1.1 秒。44 项自动化测试全部通过。

## 环境要求

- **Omarchy 4.x**（Hyprland/Wayland），已安装 **Voxtype**（`systemctl --user is-active voxtype`）
- **Codex CLI** 已通过 `codex login` 登录（使用 `~/.codex/auth.json`，不需要 API Key）
- `jq`、`curl`、`python3`，以及访问 ChatGPT 的网络

## 安装

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git --yes
~/.config/omarchy/plugins/justsay/install.sh
omarchy plugin enable justsay   # 可选：顶栏图标
```

或克隆后安装：`git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh`

## 使用

- 按住 **Right Alt** 说话，**Alt+Space** 切换；用 `codex-dictation shortcuts` 自定义按键（例如 `codex-dictation shortcuts preset capslock`）。
- 用 `codex-dictation doctor` 检查配置；`codex-dictation cancel` 取消本次录音。
- 输出始终是清洗后的单行文本，绝不按回车。以粘贴模式插入（普通应用 `Ctrl+V`，终端 `Ctrl+Shift+V`），完成后恢复原剪贴板。没有聚焦窗口时写入剪贴板并弹窗提示。

## 为什么不用本地 Whisper？

- 使用 ChatGPT/Codex 云端转写，中英混合和长句表现稳定。
- 不需要下载模型、占用 GPU/显存或加载模型；说话期间提前预热 TLS，7–31 秒语音实测转写 1–3 秒。
- 音频通过你的 Codex 登录发送到 ChatGPT；本地桥接只记录元数据，不保存录音或转写文本。需要网络和已登录的 Codex CLI。
- 需要完全离线听写？请改用本地 Whisper 方案。

## 文档

- [安装](docs/zh-CN/INSTALL.md) · [配置](docs/zh-CN/CONFIGURATION.md) · [音频](docs/zh-CN/AUDIO.md) · [排查](docs/zh-CN/TROUBLESHOOTING.md)
- [架构](docs/zh-CN/ARCHITECTURE.md) · [开发与测试](docs/zh-CN/DEVELOPMENT.md) · [第三方组件](docs/zh-CN/THIRD_PARTY.md)

云端转写使用非官方 ChatGPT 接口，可能随时变更或限流；详见[安装文档](docs/zh-CN/INSTALL.md)。MIT。与 OpenAI、Omarchy/37signals 及 Voxtype 均无隶属关系。
