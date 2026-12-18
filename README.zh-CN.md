# Codex Dictation

[English](README.md) · **中文**

**面向 [Omarchy](https://omarchy.org) 的全应用 GPT 语音输入工具，复用你的 ChatGPT/Codex 订阅。** 在浏览器、终端、编辑器、聊天窗口等任何能打字的地方，按住快捷键说话，松开后文字直接出现在光标处。无需本地模型、GPU 或 OpenAI API Key。

| 一眼看懂 | |
|---|---|
| **用在哪** | Omarchy 里的任何应用，文字输入到当前光标 |
| **怎么转写** | 通过 Codex Desktop 协议使用 ChatGPT/Codex 云端转写 |
| **需要什么** | Omarchy 4.x、Voxtype、已登录的 Codex CLI |
| **不需要什么** | 本地 Whisper/ASR、GPU、付费 API Key |
| **实测** | 31 秒中英混合长文本，云端转写 2.7 秒，完整插入 Chrome |

## 为什么选择 Codex Dictation？

本地听写隐私、离线，但想要高质量的中英混合识别，通常要下载几 GB 的模型、准备 GPU，再花时间调配置。Codex Dictation 换了一条路：通过你已经登录的 Codex 使用 ChatGPT/Codex 云端转写，然后把结果直接输入到 Omarchy 任意应用的光标处。

### 真实环境实测

测试环境：Omarchy 4.5、Voxtype 1.3.2、内置麦克风与扬声器。语音通过扬声器播放、由麦克风拾取，经过真实桥接转写后插入目标应用。

| 场景 | 音频时长 | 转写耗时 | 结果 |
|---|---|---|---|
| 中英混合长段落 | 31.0 秒 | **2.7 秒** | 完整插入 Chrome |
| 中英混合短句 | 7.4 秒 | **1.1 秒** | 按终端快捷键正确插入终端 |
| 自动化检查 | — | — | **44 项测试全部通过；CI 通过** |

数据来自本机真实端到端运行，实际耗时受网络和麦克风影响。桥接会在你说话时保持 TLS 连接预热，松手后立即开始转写。

### 和本地 Whisper 对比

| | **Codex Dictation** | **本地 Whisper 方案**（whisper.cpp、faster-whisper、Voxtype 本地模式） |
|---|---|---|
| **识别质量** | 使用 ChatGPT/Codex 云端转写，中英混合和长句表现稳定 | 取决于模型大小；小模型中英混合容易出错，大模型需要更强算力 |
| **硬件要求** | 不需要 GPU、显存或本地模型内存 | 大模型建议 GPU；纯 CPU 速度明显更慢 |
| **安装体积** | 不需要模型权重、ffmpeg 或额外运行时；只要一个小型本地桥接 | 需要下载数百 MB 到数 GB 模型，外加运行时与配置 |
| **响应速度** | 无需加载模型；7–31 秒语音实测转写 1–3 秒；说话期间提前预热 TLS | 需要加载模型再推理；耗时取决于硬件和模型 |
| **长文本** | 整段一次粘贴，普通应用和终端都能稳定输入，并恢复原剪贴板 | 也能做到，但需要额外配置输出方式 |
| **隐私** | 音频会通过你的 Codex 登录发送到 ChatGPT 转写；桥接只记元数据，不保存录音或文本 | 完全离线，音频不离开本机 |
| **账号与网络** | 需要网络和已登录的 Codex CLI；复用现有订阅，不需要 API Key | 可离线使用，无需账号 |

**如果你已经在用 ChatGPT/Codex，希望在任何 Omarchy 应用里获得高质量中英混合听写，又不想占用 GPU 或下载本地模型，Codex Dictation 就是为你准备的。** 如果你需要完全离线，请选择本地 Whisper。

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
- 输出会压成单行且绝不按回车。Voxtype 使用**粘贴模式**插入（普通应用 `Ctrl+V`，终端 `Ctrl+Shift+V`），在 Chrome 和终端中都能稳定输入，并自动恢复原剪贴板。没有聚焦输入窗口时，文字保留在剪贴板并弹窗提示。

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
