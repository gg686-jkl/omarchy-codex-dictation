# 第三方组件

Codex Dictation 本身不包含第三方代码，仅在运行时使用以下项目；本仓库不重新分发它们。

| 组件 | 许可证 | 用途 |
|---|---|---|
| [Voxtype](https://github.com/peteonrails/voxtype) | MIT | 由 Omarchy 安装。Codex Dictation 仅修改 `~/.config/voxtype/config.toml` 中的少量配置键并添加 systemd drop-in。 |
| [Omarchy](https://github.com/basecamp/omarchy) | MIT | 宿主桌面环境。Codex Dictation 使用其文档化的听写后端、后端 `shortcuts.lua` 钩子、菜单扩展和 shell 插件接口。 |
| [ffmpeg](https://ffmpeg.org/) | LGPL/GPL（系统软件包） | 由 `justsay-codex-bridge` 调用，将采集音频转码为 48 kHz 单声道 Opus/WebM；不随仓库分发。 |

Codex Dictation 内置桥接调用 `chatgpt.com/backend-api/transcribe`，这是 Codex 桌面应用用于听写的**非官方**接口。该服务属于 OpenAI，使用受你的 ChatGPT 账号条款约束。Codex Dictation 不打包也不共享任何凭据。
