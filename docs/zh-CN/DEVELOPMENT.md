# 开发与测试

```bash
tests/run.sh                         # 离线：编辑器、清洗、适配器、快捷键、桥接、插件清单
tests/e2e.sh clip.wav "expected"     # 实测：虚拟麦 → Voxtype → 云端 → foot+nvim 窗口
tests/e2e-terminal.sh clip.wav       # 实测：终端收到文字且绝不收到回车
```

`run.sh` 使用隔离配置，不触碰真实 home、服务或网络。实测脚本打开临时 `foot` 窗口（`e2e.sh` 内运行 `nvim`），焦点移开时自动中止；需要真实 Omarchy 会话（Hyprland、PipeWire）和正常工作的云端桥接。

相关文档：[架构](ARCHITECTURE.md)、[第三方组件](THIRD_PARTY.md)。
