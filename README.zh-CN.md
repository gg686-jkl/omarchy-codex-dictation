# Codex Dictation

[English](README.md) · **中文**

面向 [Omarchy](https://omarchy.org) 的云端语音输入插件。按住说话键说话，文字自动出现在光标处；复用你已有的 ChatGPT / Codex 登录完成转写，无需本地模型、GPU 或额外 API Key。录音、OSD 与文本输入由 Voxtype 负责，说话/切换快捷键可自由自定义。

## 快速开始

需要 Omarchy 4.x 且已安装 **Voxtype**、已通过 `codex login` 登录 ChatGPT，以及 `ffmpeg`、`jq`、`curl`、`python3`（Omarchy 默认自带）。

以 Omarchy 插件方式安装：

```bash
omarchy plugin add https://github.com/gg686-jkl/omarchy-codex-dictation.git
~/.config/omarchy/plugins/justsay/install.sh
```

或从 Git 克隆安装：

```bash
git clone https://github.com/gg686-jkl/omarchy-codex-dictation.git && cd omarchy-codex-dictation && ./install.sh
```

然后：

- 按住 **Right Alt** 说话，或按 **Alt+Space** 切换听写。
- 想用 Caps Lock：`codex-dictation shortcuts preset capslock`；自定义任意按键：`codex-dictation shortcuts`。
- 自检：`codex-dictation doctor`。取消当前录音：`codex-dictation cancel`。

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
