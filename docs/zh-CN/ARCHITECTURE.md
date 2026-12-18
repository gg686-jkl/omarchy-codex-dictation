# 架构

## 组件

| 组件 | 安装后的位置 | 作用 |
|---|---|---|
| `omarchy-dictation-justsay` | `~/.local/bin`（符号链接） | Omarchy 听写后端适配器。`omarchy-dictation` 由配置的说话/切换按键调用它；它用 flock 串行化按键、预检失败时拒绝开始、在 Voxtype 处于 `recording`/`transcribing` 时忽略按键，只负责启动/停止 Voxtype。 |
| `justsay`（`codex-dictation` 别名） | `~/.local/bin`（符号链接） | 命令行入口：install、activate、deactivate、status、health、preflight、shortcuts、cancel、doctor、watch、cleanup、switch-to-voxtype、rollback、uninstall。 |
| `justsay-shortcuts` | `~/.local/share/justsay/bin` | 校验并管理 `~/.config/justsay/shortcuts.json`，生成 `~/.config/justsay/shortcuts.lua`（Omarchy 听写后端钩子）。 |
| `shortcuts.json` / `shortcuts.lua` | `~/.config/justsay` | 用户快捷键配置与生成的 Lua 钩子。选择 `justsay` 后端时，钩子替代 Omarchy 默认听写键；仅在选中 Caps Lock 时禁用其锁定/Compose 行为；从不修改 `~/.config/hypr`。 |
| `justsay-asr.service` | `~/.config/systemd/user` | 仅在 127.0.0.1 运行 `justsay-codex-bridge`，使用从环境文件读取的本地 Bearer 密钥（绝不出现在命令行）并启用 systemd 加固。桥接读取 `~/.codex/auth.json`，直接上传 Voxtype 的标准 WAV，并通过 `/healthz` 在用户说话期间预热的 keep-alive TLS 连接调用 Codex Desktop 转写接口。 |
| `justsay-watch.service` | `~/.config/systemd/user` | 跟踪 Voxtype 日志中的 `Transcription failed` 并映射为通知；错误只保存在 `$XDG_RUNTIME_DIR`，不持久化。 |
| `voxtype.service.d/justsay.conf` | drop-in | 加载 `~/.config/justsay/server.env`（向 Voxtype 提供 `VOXTYPE_WHISPER_API_KEY`），设置 `RUST_LOG=warn` 防止转写文本进入日志，并拉起上述两个服务。安装器还会设置 Voxtype `output.mode = "paste"`，避免长文本/混合文本触发 `wtype` 0.4/Chrome 的 F1 keycode 问题及首字符丢失，并保持 `audio.sample_rate = 16000`，使 Voxtype 的 remote WAV 按正常速度播放。 |
| `justsay-postprocess` | Voxtype `[output.post_process]` | 从 stdin 读取转写文本，应用可选 `~/.config/justsay/dictionary.json` 替换，重新清洗为单行后写到 stdout。无聚焦窗口时写入剪贴板、不输出文本并发送通知。 |
| `Widget.qml` + `manifest.json` | Omarchy shell 插件 `justsay` | 顶栏图标。监视 Voxtype 状态文件（inotify）并轮询 `codex-dictation health --json`。 |
| 菜单项 | `~/.config/omarchy/extensions/omarchy-menu.jsonc`，位于标记之间 | *Setup › Defaults › Dictation › Codex Dictation (cloud)*、*Remove › Dictation › Codex Dictation*；同时覆盖 Voxtype 行，使选择 Voxtype 时先恢复本地设置。 |

## 为什么这样设计

- **复用 Voxtype 而不是替换它。** Voxtype 已提供录音、OSD、带剪贴板回退的粘贴模式输入、修饰键释放等待和取消功能。其 remote Whisper 模式使用 OpenAI `/v1/audio/transcriptions` 形状，本地桥接提供同一接口。
- **通过 Omarchy 官方后端钩子自定义快捷键。** 选择听写后端时，Omarchy 会加载 `~/.config/<backend>/shortcuts.lua`。Codex Dictation 根据 `shortcuts.json` 生成该文件：解除 Omarchy 默认听写键并绑定配置的按键，因此用户可以选择 Caps Lock、鼠标侧键、F9、组合键或全部清空，而无需编辑 `~/.config/hypr`。切换后端或移除 Codex Dictation 时恢复 Omarchy 默认绑定。
- **改键而不是替换整个配置。** `justsay-edit` 精确修改 TOML 中指定 section 的单个 `key = value` 行并记录原始值，因此停用只恢复 Codex Dictation 改过的键，即使你之后又改了其他设置。
- **语言 `auto`。** Voxtype remote 模式会忽略语言数组，只使用第一个值；不设置语言可让上游自动识别中文、英文和中英混说。
- **16 kHz 采集。** Voxtype 的 remote-WAV 路径要求 `audio.sample_rate = 16000`；在 Voxtype 1.3.2 上，把采集率设得更高（例如 48000）可能上传一段慢 3 倍的 WAV。安装器固定为 16000，`doctor` 会对其他值给出警告。
- **绝不静默回退。** 桥接或上游失败时，Voxtype 报错且不插入内容；Codex Dictation 绝不会切换到本地模型或付费 API。

## 失败场景（在 Omarchy 4.5 / Voxtype 1.3.2 / justsay-codex-bridge 0.4.2 上验证）

| 条件 | 结果 |
|---|---|
| 录音前桥接已停止 | 预检拒绝录音并弹窗通知。 |
| 录音中桥接被杀 | Voxtype 记录 `Connection refused`，不插入任何内容，watcher 发送通知；systemd 重启桥接。 |
| Codex token 过期或缺失 | 预检拒绝并提示 `codex login`；上游 401 转为通知。 |
| 上游不可达或离线 | 桥接返回 502，不插入内容并弹窗通知；预检也会检查默认路由。 |
| 本地密钥错误或缺失 | 桥接返回 401，`codex-dictation doctor` 会标记密钥文件缺失或本地密钥不一致。 |
| 无语音或结果为空 | 不输入任何内容。 |
| 无聚焦窗口 | 文字写入剪贴板并弹窗通知。 |
| 转写进行中再次按键 | 忽略并弹窗通知。 |
| 文本包含换行或转义符 | 压平为单行并剥离控制字符。 |
