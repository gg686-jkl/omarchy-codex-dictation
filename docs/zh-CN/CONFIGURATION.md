# 配置

Codex Dictation 的配置集中在 `~/.config/justsay/` 与 `~/.config/voxtype/` 下的少量文件。Voxtype 的配置键由安装器管理；用户通常需要调整的内容都可以通过 `codex-dictation` 命令完成（原 `justsay` 命令保留为兼容别名）。

## 使用方式

| 操作 | 默认按键（可自定义） |
|---|---|
| 开始 / 结束听写（切换模式） | **Alt+Space** |
| 按住说话 / 松开结束（对讲模式） | 按住 **Right Alt** |
| 取消本次录音 | 中键点击顶栏图标，或运行 `codex-dictation cancel` |
| 运行诊断 | 右键点击顶栏图标，或运行 `codex-dictation doctor` |
| 查看状态 | `codex-dictation status` / `codex-dictation health` |

## 自定义快捷键

快捷键保存在 `~/.config/justsay/shortcuts.json`，由 `codex-dictation shortcuts` 管理，**不需要手动修改 Hyprland 配置**。Codex Dictation 会生成 `~/.config/justsay/shortcuts.lua`，通过 Omarchy 官方的听写后端钩子生效；当选择 Codex Dictation 作为听写后端时，该文件负责绑定听写按键。

```bash
codex-dictation shortcuts show                        # 查看当前按键和 Caps Lock 状态
codex-dictation shortcuts preset capslock             # 预设：Caps Lock 按住说话 + Alt+Space 切换
codex-dictation shortcuts preset default              # 恢复 Omarchy 默认：Right Alt + Alt+Space
codex-dictation shortcuts add push-to-talk right-alt  # 追加按键（可同时保留多个说话键）
codex-dictation shortcuts add push-to-talk mouse-back # 鼠标侧键（支持 back/forward/middle）
codex-dictation shortcuts set toggle "SUPER + F9"     # 改为任意 Hyprland 键位/组合键
codex-dictation shortcuts remove push-to-talk capslock
codex-dictation shortcuts reset                       # 重置为默认
codex-dictation shortcuts apply                       # 手动修改 JSON 后重新生成并重载
```

操作类型为 `push-to-talk`（别名：`push_to_talk`、`ptt`、`hold`）与 `toggle`。按键可以用逗号分隔或作为多个参数传入；使用 `none` 清空列表。

内置别名：

- `capslock` -> `code:66`
- `right-alt` -> `ALT + Alt_R`（包含 AltGr 布局处理）
- `left-alt`、`right-ctrl`、`left-ctrl`、`right-shift`、`left-shift`、`right-super`、`left-super`
- `mouse-back`（`mouse:275`）、`mouse-forward`（`mouse:276`）、`mouse-middle`（`mouse:274`）

也可以直接填写 Hyprland 键位，例如 `F9`、`SUPER + D`、`code:66`、`mouse:275`。写入生成的 Lua 前会校验键位格式。

### Caps Lock 说明

- 选择 Caps Lock 时，Codex Dictation 会在 Hyprland 中加入 `caps:none` 并移除 Omarchy 的 `omarchy:shift_caps_compose`，避免听写时切换大小写锁定；从配置中移除 Caps Lock 后会恢复 Omarchy 默认行为。
- 因此当 Caps Lock 作为听写键时，它原本的大小写锁定和 Shift+CapsLock Compose 会被禁用；Shift 输入大写字母不受影响。
- 如果你在 `~/.config/hypr/input.lua` 中自定义了 `kb_options`，使用 Caps Lock 时请自行在该值中加入 `caps:none`；`codex-dictation shortcuts show` 和 `codex-dictation doctor` 会检测并提示。
- 快捷键属于 Codex Dictation 后端配置：切换到其他听写后端时会自动恢复 Omarchy 默认绑定；卸载或回滚 Codex Dictation 会移除生成的快捷键钩子。

## 自定义词表

如果某些技术名词或中英混说词汇经常被 ASR 听错，可创建 `~/.config/justsay/dictionary.json`（修改后**立即生效，无需重启**）：

```json
{
  "opencc": "t2s",
  "replacements": {
    "vox type": "Voxtype",
    "codex asr": "codex-asr",
    "omarchy": "Omarchy"
  }
}
```

设置 `"opencc": "t2s"`（需本机安装 [OpenCC](https://github.com/BYVoid/OpenCC)，例如 Arch 的 `opencc` 包）可离线将云端偶尔吐出的繁体中文强制转为简体，同时保持英文原样；不需要时省略该字段。纯 ASCII 词条按英文词边界不区分大小写匹配；含中文/非 ASCII 词条按子串匹配。长词组优先执行，替换结果会再次经过安全清洗，确保不会引入换行或控制字符。无效 JSON 会安全地直接透传原文。

## 文件位置

| 路径 | 用途 |
|---|---|
| `~/.config/justsay/shortcuts.json` | 用户快捷键偏好（卸载/重装后保留）。 |
| `~/.config/justsay/shortcuts.lua` | 生成的 Omarchy 听写后端钩子，不要手工编辑。 |
| `~/.config/justsay/dictionary.json` | 可选替换词表与 OpenCC 配置。 |
| `~/.config/justsay/server.env` | 本地回环密钥与 `PIPEWIRE_NODE`（权限 0600，由安装器管理）。 |
| `~/.config/voxtype/config.toml` | 安装器修改的 Voxtype 配置；原始值记录在 `~/.local/state/justsay/state.json`。 |

相关文档：[音频](AUDIO.md)、[排查](TROUBLESHOOTING.md)、[安装](INSTALL.md)。
