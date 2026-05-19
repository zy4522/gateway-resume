# Gateway Resume Skill

> Gateway断点续跑监控脚本 - AI自动唤醒并继续执行

**一句话介绍**：Gateway重启后，AI自动收到消息并继续执行之前的工作。

---

## 快速开始（3步）

### 1. 安装

```bash
# ClawHub（推荐）
openclaw skills install gateway-resume

# GitHub下载
git clone https://github.com/openclaw/skills.git
cd skills/gateway-resume/scripts
bash INSTALL.sh
```

### 2. 配置用户ID（必须）

```bash
vi ~/.openclaw/config/gateway_resume_config.json
```

设置你的用户ID：
```json
{
  "notify_target": "user:你的用户ID"
}
```

获取用户ID：`openclaw channels status`

### 3. 启动监控脚本

```bash
python3 ~/.openclaw/scripts/gateway_resume_monitor.py
```

---

## 测试验证

```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```

---

## 工作原理

```
Gateway重启 → 监控脚本检测 → openclaw agent命令通知Agent
→ Agent自动唤醒 → 读MEMORY.md待办 → 继续执行
```

---

## 核心优势

| 特性 | 说明 |
|------|------|
| **通用** | 所有OpenClaw用户可用（飞书/Telegram/Slack） |
| **独立** | 不依赖特定skill（openclaw agent内置） |
| **简单** | 用户只需配置3个参数 |

---

## 文件结构

```
gateway-resume/
├── SKILL.md                              # AI行为规范（详细）
├── README.md                             # 安装指南（本文档）
├── CHANGELOG.md                          # 版本记录
└── scripts/
    ├── gateway_resume_monitor.py         # 监控脚本（核心）
    ├── gateway_resume_config.json        # 配置模板
    ├── CONFIG_GUIDE.md                   # 配置说明
    ├── INSTALL.sh                        # 一键安装
    └── TEST.sh                           # 测试脚本
```

---

## 适用场景

- Gateway意外重启后恢复任务
- 用户主动重启Gateway后继续工作
- 系统维护重启后自动恢复

---

## 许可

MIT License - 自由使用、修改、分发