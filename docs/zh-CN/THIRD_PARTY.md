# 第三方组件

Codex Dictation 本身不包含第三方代码，仅在运行时使用以下项目：

| 组件 | 许可证 | 用途 |
|---|---|---|
| [Voxtype](https://github.com/peteonrails/voxtype) | MIT | 由 Omarchy 安装。Codex Dictation 使用其 remote Whisper 模式、状态/WAV 输出和粘贴模式输入，修改少量配置键并添加 systemd drop-in。 |
| [Omarchy](https://github.com/basecamp/omarchy) | MIT | 宿主桌面；听写后端钩子、菜单扩展和 shell 插件接口。 |

内置桥接调用 `chatgpt.com/backend-api/transcribe`，这是 Codex Desktop 使用的**非官方**接口，属于 OpenAI 并受你的 ChatGPT 账号条款约束。本项目不打包也不共享任何凭据。
