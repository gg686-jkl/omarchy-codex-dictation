# 配置

配置位于 `~/.config/justsay/` 与 `~/.config/voxtype/`。Voxtype 配置键由安装器管理；日常调整使用 `codex-dictation` 命令（`justsay` 为兼容别名）。

## 使用方式

| 操作 | 默认 |
|---|---|
| 按住说话 | 按住 **Right Alt** |
| 切换听写 | **Alt+Space** |
| 取消本次录音 | 顶栏图标中键，或 `codex-dictation cancel` |
| 运行诊断 | 顶栏图标右键，或 `codex-dictation doctor` |
| 查看状态 | `codex-dictation status` / `codex-dictation health` |

## 快捷键

快捷键保存在 `~/.config/justsay/shortcuts.json`，由 `codex-dictation` 生成 Omarchy 的 `shortcuts.lua` 钩子。不要手动修改 Hyprland 配置。

```bash
codex-dictation shortcuts show
codex-dictation shortcuts preset capslock   # Caps Lock 按住 + Alt+Space
codex-dictation shortcuts preset default    # Right Alt + Alt+Space
codex-dictation shortcuts add push-to-talk mouse-back
codex-dictation shortcuts set toggle "SUPER + F9"
codex-dictation shortcuts remove push-to-talk capslock
codex-dictation shortcuts reset | apply
```

内置别名：`capslock`、`right-alt`、`left-alt`、`right-ctrl`、`left-ctrl`、`right-shift`、`left-shift`、`right-super`、`left-super`、`mouse-back`、`mouse-forward`、`mouse-middle`。也支持 `F9`、`SUPER + D`、`code:66`、`mouse:275` 等 Hyprland 键位。

### Caps Lock

- 选择 Caps Lock 会加入 `caps:none` 并移除 `omarchy:shift_caps_compose`；移除 Caps Lock 后恢复 Omarchy 默认值。Shift 仍可输入大写字母。
- 如果 `~/.config/hypr/input.lua` 覆盖了 `kb_options`，请自行加入 `caps:none`；`shortcuts show` 和 `doctor` 会给出警告。

## 自定义词表

创建 `~/.config/justsay/dictionary.json` 可修正常见误识别词（立即生效）：

```json
{
  "opencc": "t2s",
  "replacements": {
    "vox type": "Voxtype",
    "codex dictation": "Codex Dictation",
    "omarchy": "Omarchy"
  }
}
```

`opencc`（`t2s`）需要安装 `opencc` 包，仅把繁体转为简体。ASCII 词条按英文词边界不区分大小写匹配，非 ASCII 词条按子串匹配；长词优先，替换结果会再次清洗。无效 JSON 会被安全忽略。

## 文件位置

| 路径 | 用途 |
|---|---|
| `~/.config/justsay/shortcuts.json` | 快捷键偏好（卸载/重装后保留）。 |
| `~/.config/justsay/shortcuts.lua` | 生成的 Omarchy 钩子，不要手动编辑。 |
| `~/.config/justsay/dictionary.json` | 可选替换词表与 OpenCC 配置。 |
| `~/.config/justsay/server.env` | 回环端口与桥接密钥（权限 0600），由安装器管理。 |
| `~/.config/voxtype/config.toml` | 安装器修改的 Voxtype 配置；原始值在 `~/.local/state/justsay/state.json`。 |

相关文档：[音频](AUDIO.md)、[排查](TROUBLESHOOTING.md)、[安装](INSTALL.md)。
