# 架构

所有本地组件只监听回环地址。不使用本地 ASR 模型、GPU 或 `ffmpeg`。

## 系统总览

```mermaid
flowchart LR
  U["用户按键<br/>Right Alt / Caps Lock / Alt+Space"] --> H["shortcuts.lua<br/>~/.config/justsay"]
  H --> A["适配器<br/>flock + 预检"]
  A -->|"record start / stop"| V["Voxtype<br/>OSD、WAV、输出"]
  M["麦克风<br/>16 kHz"] --> V
  A -->|"GET /healthz<br/>预热 TLS"| B["本地桥接<br/>127.0.0.1:8788"]
  V -->|"WAV + 本地密钥<br/>/v1/audio/transcriptions"| B
  B -->|"HTTPS keep-alive<br/>Codex 登录"| C["ChatGPT 转写"]
  C -->|"转写文本"| B
  B --> V
  V --> P["justsay-postprocess<br/>清洗 / 词表 / 焦点"]
  P -->|"有聚焦窗口"| O["当前应用<br/>粘贴模式"]
  P -.->|"无聚焦窗口"| K["剪贴板 + 通知"]
  W["justsay-watch.service"] -.->|"Voxtype 错误日志"| N["桌面通知"]
```

## 一次听写的时序

```mermaid
sequenceDiagram
  actor U as 用户
  participant A as 适配器
  participant B as 桥接
  participant V as Voxtype
  participant C as ChatGPT
  participant P as 后处理
  participant App as 当前应用

  U->>A: 按住或切换按键
  A->>B: 预检 GET /healthz（预热 TLS）
  A->>V: record start
  V-->>V: 采集 16 kHz WAV
  U->>A: 松开或切换停止
  A->>V: record stop
  V->>B: POST WAV + 本地密钥
  B->>C: 转发 WAV（Codex 请求头）
  C-->>B: 转写文本
  B-->>V: 转写文本
  V->>P: stdin
  P-->>V: 清洗后的单行文本
  alt 有聚焦窗口
    V->>App: 粘贴 Ctrl+V（终端 Ctrl+Shift+V）
  else 无聚焦窗口
    P->>App: 剪贴板 + 弹窗通知
  end
```

## 失败处理

```mermaid
flowchart TD
  PRE{"预检通过？"} -->|"否：桥接未运行 / 登录 / 离线"| STOP["不录音 + 弹窗"]
  PRE -->|"是"| TX["云端转写"]
  TX -->|"401/403/429/5xx、超时或离线"| FAIL["不插入内容 + 通知"]
  TX -->|"转写期间按键"| IGN["忽略 + 通知"]
  TX -->|"200 返回文本"| EMPTY{"清洗后为空？"}
  EMPTY -->|"是"| NONE["不插入任何内容"]
  EMPTY -->|"否"| FOCUS{"有聚焦窗口？"}
  FOCUS -->|"是"| PASTE["粘贴一次 + 恢复剪贴板"]
  FOCUS -->|"否"| CLIP["剪贴板 + 通知"]
```

## 设计约束

- **只用云端：** 通过 Codex 登录使用 ChatGPT 转写；不使用本地模型、GPU、`ffmpeg`，也不回退到付费 API。
- **音频：** 默认原始麦克风 16 kHz 采集；不使用 WebRTC 干净麦克风滤镜；桥接原样转发 Voxtype 的 WAV。
- **输出：** 清洗后的单行文本，粘贴模式兼容 Chrome/终端，恢复剪贴板，绝不自动提交。
- **隐私与并发：** 密钥不进 argv；桥接只记元数据；不保存录音或转写文本；`flock` 保证单会话。
