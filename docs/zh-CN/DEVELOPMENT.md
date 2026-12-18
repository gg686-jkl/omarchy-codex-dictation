# 开发与测试

```bash
tests/run.sh                         # 离线测试套件（配置编辑器、清洗、适配器、快捷键、桥接、插件清单）
tests/e2e.sh clip.wav "expected"     # 端到端实测：虚拟麦 → Voxtype → 云端 → 临时 foot+nvim 窗口
tests/e2e-terminal.sh clip.wav       # 终端安全实测：验证绝不向终端发送回车
```

实测脚本会打开独立的 `foot` 测试窗口（`tests/e2e.sh` 内部运行 `nvim`），焦点移开时会自动中止，绝不会向日常窗口误输入。它们需要真实的 Omarchy 会话（Hyprland、PipeWire）以及正常工作的云端桥接。

离线测试套件不会触碰真实 home 目录、服务或网络；快捷键配置测试在隔离的 `XDG_CONFIG_HOME` 中进行。

相关文档：[架构](ARCHITECTURE.md)、[第三方组件](THIRD_PARTY.md)。
