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

## 实测数据：云端模型，本地级安装体积

以下结果来自参考机器上的端到端真实声卡闭环测试（Omarchy 4.5、Voxtype 1.3.2、内置麦克风和扬声器）。测试语音由扬声器播放、麦克风拾取，然后走真实的 `Voxtype → bridge → ChatGPT 转写 → 粘贴` 链路，没有使用模拟识别器或假音频设备。

| 测试 | 音频 | 实测结果 |
|---|---|---|
| 中英混合，终端粘贴 | 7.4 秒，16 kHz WAV | 上传时长为 **7.4 秒**；云端转写 **1.14 秒**；文字成功粘贴到 `foot`，开头字符无丢失 |
| 中英混合长文本，Chrome 文本框 | 31.0 秒，16 kHz WAV | 上传时长为 **31.0 秒**（991,256 字节）；云端转写 **2.69 秒**；完整输出 283 字节，开头和结尾句子都完整；没有跳转 Chrome 帮助页，没有 F1 keycode 问题，也没有只出一半 |
| Keep-alive 桥接 | 连续两次请求 | 复用同一条 TLS 连接；说话期间提前预热连接 |
| 自动检查 | 44 项测试 + shellcheck | **44 passed, 0 failed**；shellcheck 无警告；CI 通过 |

测试语音是合成的，因此有一个品牌名在“扬声器 → 麦克风”的空气回放中被听错；但管线没有丢失、截断或放慢任何文字。真实近距离麦克风输入会更清晰。

## 为什么不用本地 Whisper？

| | **Codex Dictation** | 典型的本地 Whisper 方案（whisper.cpp、faster-whisper、Voxtype 本地模式） |
|---|---|---|
| **模型与硬件** | 通过现有登录使用 ChatGPT/Codex 云端模型；**不需要本地模型、GPU，也不占内存/显存** | 需要下载数百 MB 到数 GB 的模型权重；大模型通常需要 GPU/显存才有好速度；纯 CPU 更慢 |
| **启动与延迟** | 无需加载模型；桥接在你说话时提前预热 TLS 连接。实测 7–31 秒音频的云端转写耗时 **1.1–2.7 秒** | 需要把模型加载进内存；转写耗时高度依赖模型大小和硬件 |
| **中英混合识别** | 与 Codex Desktop 使用同一个云端模型；上面的 31 秒混合测试完整、自然 | 小模型混合识别准确率会明显下降；想做好中英混说通常要用大模型和更多算力 |
| **长文本与安全输入** | 粘贴模式避开 `wtype` 0.4/Chrome 的 F1 跳转和首字丢失，并恢复原剪贴板 | 本地方案常用同一套 `wtype` 输出路径；若保持 `type` 模式也会遇到同样的 F1/Chrome 跳转和丢字问题 |
| **磁盘与依赖** | 不需要 Whisper 权重、`ffmpeg` 或 `parec`；只需要 `jq`、`curl`、`python3` | 需要管理模型文件、运行时/GPU 库和配置 |
| **网络与隐私** | 需要网络和已登录的 ChatGPT/Codex 账号；音频会上传到 ChatGPT 转写。本地桥接只记录格式/时长元数据，不保存录音和转写文本 | 完全离线；音频不离开本机 |

**一句话总结：** 如果你需要完全离线的本地听写，应该用本地 Whisper。如果你已经在用 ChatGPT/Codex，希望在任何 Omarchy 应用里用一个快捷键获得云端模型的中英混合识别质量，同时不想折腾 GPU、模型下载和庞大的本地部署，Codex Dictation 复用 Codex Desktop 的转写链路，配合安全的粘贴输出和一个极小的本地桥接。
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
