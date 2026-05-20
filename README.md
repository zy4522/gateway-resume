# Gateway Resume Skill

> Gateway断点续跑 / Resume on Reboot — AI自动唤醒并继续执行

**一句话介绍**：Gateway重启后，AI自动收到消息并继续执行之前的工作。

**One-liner**: After Gateway reboots, the AI is automatically notified and resumes pending work.

---

## 快速开始 / Quick Start（3步）

### 1. 安装 / Install

```bash
# ClawHub（推荐 / Recommended）
openclaw skills install gateway-resume

# GitHub下载 / Download from GitHub
git clone https://github.com/openclaw/skills.git
cd skills/gateway-resume/scripts
bash INSTALL.sh
```

### 2. 配置用户ID（必须 / Required）

```bash
vi ~/.openclaw/config/gateway_resume_config.json
```

设置你的用户ID / Set your user ID：
```json
{
  "notify_target": "user:你的用户ID / your-user-id"
}
```

获取用户ID / Get user ID：`openclaw channels status`

### 3. 启动监控脚本 / Start Monitor

```bash
python3 ~/.openclaw/scripts/gateway_resume_monitor.py
```

---

## 测试验证 / Test Verification

### 基础测试 / Basic Test
```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```

### 实际验证结果 / Verified Results（2026-05-19）

| 测试项 / Test Item | 结果 / Result |
|--------|------|
| 监控脚本检测重启 / Monitor detects reboot | ✅ 成功（30秒间隔 / 30s interval）|
| 通知发送 / Notification sent | ✅ 成功 |
| Agent自动唤醒 / Agent auto-wakes | ✅ 成功（读取MEMORY.md）|
| 自动继续执行 / Auto-resumes tasks | ✅ 成功 |
| 任务完成汇报 / Completion report | ✅ 成功 |

**完整流程验证 / Full Flow**：
1. Gateway重启 → 监控脚本检测（PID变化 / PID changed）
2. 发送通知 / Send notification
3. Agent自动唤醒 → 读取MEMORY.md待办 / reads todos
4. 自动继续执行待办任务 / Resumes pending tasks
5. 更新MEMORY.md标记完成 / Marks tasks done
6. 发送汇报消息 / Sends report

---

## 已知问题与限制 / Known Issues

### 1. Agent执行完任务后不会持续在线 / Agent doesn't stay online after tasks
**现象 / Symptom**：Agent完成任务后结束运行，需再次发消息唤醒。

**原因 / Cause**：`openclaw agent` 启动的是独立embedded agent，执行完即结束。

**解决方案 / Solution**：任务完成后Agent会发送汇报消息，用户收到后可继续对话。

### 2. `--reply-account` 参数必须配置 / `--reply-account` is required
**现象 / Symptom**：不使用 `--reply-account` 参数时回复可能发送失败。

**解决方案 / Solution**：监控脚本已内置 `--reply-account` 参数。

---

## 配置说明 / Configuration

### 必需配置 / Required
编辑 `~/.openclaw/config/gateway_resume_config.json`：

```json
{
  "notify_channel": "feishu",
  "notify_target": "user:你的用户ID / your-user-id",
  "notify_agent": "main"
}
```

**获取用户ID / Get user ID**：`openclaw channels status`

### systemd服务（推荐 / Recommended）

```bash
# 创建systemd服务 / Create systemd service
sudo tee /etc/systemd/system/gateway-resume.service << 'EOF'
[Unit]
Description=Gateway Resume Monitor (OpenClaw断点续跑监控)
After=network.target

[Service]
Type=simple
ExecStart=/usr/bin/python3 /root/.openclaw/skills/gateway-resume/scripts/gateway_resume_monitor.py
Restart=always
RestartSec=10
User=root
WorkingDirectory=/root/.openclaw
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# 启动服务 / Start service
sudo systemctl daemon-reload
sudo systemctl enable gateway-resume.service
sudo systemctl start gateway-resume.service
```

---

## 工作原理 / How It Works

```
Gateway重启 / Reboot
→ 监控脚本检测（30秒间隔 / 30s poll）
→ openclaw agent命令通知Agent
→ Agent自动唤醒 → 读MEMORY.md待办
→ 自动继续执行 → 更新MEMORY.md
→ 发送汇报消息给用户
```

---

## 核心优势 / Key Features

| 特性 / Feature | 说明 / Description |
|------|------|
| **通用 / Universal** | 所有OpenClaw用户可用（飞书/Telegram/Slack） |
| **独立 / Standalone** | 不依赖特定skill |
| **简单 / Simple** | 用户只需配置3个参数 / 3 params only |
| **可靠 / Reliable** | 经过实际验证 / Verified in production |

---

## 文件结构 / File Structure

```
gateway-resume/
├── SKILL.md                              # AI行为规范 / AI behavior spec
├── README.md                             # 安装指南 / Install guide
├── CHANGELOG.md                          # 版本记录 / Changelog
└── scripts/
    ├── gateway_resume_monitor.py         # 监控脚本 / Monitor script (core)
    ├── gateway_resume_config.json        # 配置模板 / Config template
    ├── CONFIG_GUIDE.md                   # 配置说明 / Config guide
    ├── INSTALL.sh                        # 一键安装 / One-click install
    └── TEST.sh                           # 测试脚本 / Test script
```

---

## 适用场景 / Use Cases

- Gateway意外重启后恢复任务 / Recover after unexpected reboot
- 用户主动重启Gateway后继续工作 / Resume after manual restart
- 系统维护重启后自动恢复 / Auto-recover after maintenance

---

## 许可 / License

MIT License — 自由使用、修改、分发 / Free to use, modify, distribute.