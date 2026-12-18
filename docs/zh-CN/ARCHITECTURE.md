# 架构

Codex Dictation 的架构图一览：本地组件只监听回环地址，转写在云端完成，不使用本地 ASR 模型、GPU 或 `ffmpeg`。

## 系统总览

```mermaid
flowchart LR
  subgraph USER["用户"]
    KEY["按住 Right Alt / Caps Lock<br/>或 Alt+Space 切换"]
    APP["当前应用<br/>浏览器、终端、编辑器、聊天窗口"]
  end

  subgraph LOCAL["本机（Omarchy / Hyprland）"]
    HOOK["shortcuts.lua<br/>由 ~/.config/justsay/shortcuts.json 生成"]
    ADAPT["omarchy-dictation-justsay<br/>flock + 预检 + 启停"]
    VOX["Voxtype 守护进程<br/>录音、OSD、remote WAV、文本输出"]
    MIC["麦克风输入<br/>16 kHz 单声道采集"]
    POST["justsay-postprocess<br/>清洗、词表、OpenCC、焦点检查"]
    BRIDGE["justsay-codex-bridge<br/>127.0.0.1:8788，本地 Bearer 鉴权"]
    WATCH["justsay-watch.service<br/>错误通知"]
  end

  subgraph CLOUD["云端"]
    API["chatgpt.com/backend-api/transcribe<br/>Codex Desktop 协议"]
  end

  KEY --> HOOK --> ADAPT
  ADAPT -->|"预检 + GET /healthz<br/>（预热 TLS）"| BRIDGE
  ADAPT -->|"record start / stop"| VOX
  MIC -->|"sample_rate = 16000"| VOX
  VOX -->|"POST /v1/audio/transcriptions<br/>WAV + 本地密钥"| BRIDGE
  BRIDGE -->|"HTTPS keep-alive TLS<br/>Codex 登录请求头"| API
  API -->|"转写结果"| BRIDGE
  BRIDGE --> VOX
  VOX -->|"stdin"| POST
  POST -->|"有聚焦窗口"| APP
  POST -.->|"无聚焦窗口"| CLIP["写入剪贴板 + 弹窗通知"]
  WATCH -.->|"日志：Transcription failed"| NOTE["桌面通知"]
```

## 一次听写的时序

```mermaid
sequenceDiagram
  autonumber
  actor U as 用户
  participant A as 适配器
  participant H as 健康检查 / 预检
  participant B as 本地桥接
  participant V as Voxtype
  participant C as ChatGPT 转写接口
  participant P as 后处理
  participant W as 当前窗口

  U->>A: 按住或切换听写键
  A->>H: preflight --notify
  H->>B: GET /healthz
  B-->>H: 就绪 + 预热上游 TLS
  H-->>A: ok
  A->>V: record start
  V-->>V: 采集 16 kHz 单声道 WAV
  U->>A: 松开或切换停止
  A->>V: record stop
  V->>B: POST /v1/audio/transcriptions (WAV)
  B->>C: 携带 Codex 请求头转发 WAV
  C-->>B: 转写文本
  B-->>V: 转写文本
  V->>P: stdin
  P-->>V: 清洗后的单行文本
  alt 有聚焦输入窗口
    V->>W: 粘贴（Ctrl+V，终端为 Ctrl+Shift+V）
    Note over V,W: 后台恢复原剪贴板
  else 无聚焦窗口
    P->>W: 写入剪贴板 + 弹窗通知
    P-->>V: 空输出，不输入任何字符
  end
```

## 安装后的目录与文件

```mermaid
flowchart TB
  INSTALL["codex-dictation install<br/>幂等、无需 sudo"]

  subgraph BIN["~/.local/bin"]
    CMD["codex-dictation + justsay<br/>omarchy-dictation-justsay"]
  end

  subgraph APP["~/.local/share/justsay"]
    FILES["bin/：CLI、适配器、桥接、后处理、快捷键工具<br/>systemd/ 与 menu/ 模板"]
  end

  subgraph CONFIG["~/.config"]
    JUSTSAY["justsay/<br/>server.env (0600)、shortcuts.json/lua<br/>可选 dictionary.json"]
    VOXCFG["voxtype/config.toml<br/>remote 模式、16 kHz、粘贴、后处理<br/>原始值保存于 state.json"]
    SYSTEMD["systemd/user/<br/>justsay-asr.service<br/>justsay-watch.service<br/>voxtype.service.d/justsay.conf"]
    OMARCHY["omarchy/<br/>菜单项 + 默认后端 justsay<br/>可选插件 justsay（Widget.qml）"]
  end

  subgraph STATE["~/.local/state/justsay"]
    ST["state.json<br/>backups/（含旧 WebRTC 配置备份）<br/>reports/（清理报告）"]
  end

  INSTALL --> CMD
  INSTALL --> FILES
  INSTALL --> JUSTSAY
  INSTALL --> VOXCFG
  INSTALL --> SYSTEMD
  INSTALL --> OMARCHY
  INSTALL -.-> ST
  CMD --> FILES
  SYSTEMD -->|EnvironmentFile| JUSTSAY
  SYSTEMD -->|drop-in| VOXCFG
```

## 失败场景

```mermaid
flowchart TD
  START(["触发听写"]) --> PRE{"预检通过？<br/>Voxtype + 桥接 + 登录 + 网络"}
  PRE -->|"否：本地桥接未运行"| PREF["不录音<br/>弹窗说明原因"]
  PRE -->|"否：登录过期或缺失"| AUTHF["提示运行 codex login<br/>不录音"]
  PRE -->|"否：离线"| NETF["不录音<br/>绝不静默降级"]
  PRE -->|"是"| REC["录制 16 kHz 单声道 WAV"]
  REC -->|录音中重复按键| IGN["忽略重复按下"]
  REC -->|录音中桥接被杀| BF["Connection refused<br/>不插入内容；watcher 弹窗通知"]
  REC -->|停止录音| TX{"桥接上传"}
  TX -->|转写中再次按键| TF["忽略并弹窗通知"]
  TX -->|"上游 401/403"| UF["不插入内容<br/>通知登录过期或被拒绝"]
  TX -->|"本地密钥不一致或缺失"| KF["桥接返回 401<br/>不插入内容；doctor 标记密钥文件/密钥不一致"]
  TX -->|"429、5xx、超时或离线"| EF["桥接返回 502/错误<br/>不插入内容 + 通知"]
  TX -->|"200 返回转写文本"| EMPTY{"清洗后为空？"}
  EMPTY -->|"是"| NF["不输入任何内容<br/>无语音通知"]
  EMPTY -->|"否"| SAN["单行清洗<br/>剥离控制符/ANSI/双向控制符 + 词表"]
  SAN --> FOCUS{"有聚焦窗口？"}
  FOCUS -->|"是"| PASTE["粘贴一次<br/>恢复原剪贴板"]
  FOCUS -->|"否"| CLIPF["剪贴板回退 + 通知"]
```

## 设计约束

- **只用云端：** 通过 Codex 登录使用 ChatGPT 转写；不使用本地模型、GPU、`ffmpeg`，也不回退到付费 API。
- **音频链路：** 默认原始麦克风，16 kHz 采集；不使用 WebRTC 干净麦克风滤镜；桥接原样上传 Voxtype 的 WAV。
- **输出安全：** 单行清洗后的文本，粘贴模式保证 Chrome/终端可靠插入，恢复剪贴板，绝不自动提交。
- **隐私：** 密钥绝不出现在命令行参数中；桥接只记录元数据；不在磁盘保存录音或转写文本。
- **单会话：** `flock` 串行化按键；录音或转写期间再次按键会被忽略。
