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

### 基础测试
```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```

### 实际验证结果（2026-05-19）

| 测试项 | 结果 |
|--------|------|
| 监控脚本检测重启 | ✅ 成功（30秒间隔检测）|
| 通知发送 | ✅ 成功（使用 `--reply-account` 参数）|
| Agent自动唤醒 | ✅ 成功（读取MEMORY.md）|
| 自动继续执行 | ✅ 成功（完成待办任务并汇报）|
| 任务完成汇报 | ✅ 成功（messageId确认）|

**完整流程验证**：
1. Gateway重启 → 监控脚本检测（PID变化）
2. 发送通知：`openclaw agent --agent main --message "Gateway已重启..." --deliver --reply-account main`
3. Agent自动唤醒 → 读取MEMORY.md待办
4. 自动继续执行待办任务（如：检查磁盘、清理临时文件）
5. 更新MEMORY.md标记任务完成
6. 发送汇报消息给用户

---

## 已知问题与限制

### 1. Agent执行完任务后不会持续在线
**现象**：Agent完成任务后会结束运行，用户感觉不到Agent"在线"，需要再次发消息才能唤醒当前对话的Agent。

**原因**：`openclaw agent` 命令启动的是独立的embedded agent运行，执行完就结束，不会保持session连接。

**解决方案**：
- 任务完成后Agent会发送汇报消息，用户收到后可继续发消息对话
- 如需持续在线，考虑使用 feishu-agent-send 等专用方案

### 2. `--reply-account` 参数必须配置
**现象**：如果不使用 `--reply-account` 参数，Agent回复可能发送失败（`LarkClient[default]: appId and appSecret are required`）。

**解决方案**：监控脚本已内置 `--reply-account` 参数，确保使用正确的飞书账号发送回复。

---

## 配置说明

### 必需配置
编辑 `~/.openclaw/config/gateway_resume_config.json`：

```json
{
  "notify_channel": "feishu",
  "notify_target": "user:你的用户ID",
  "notify_agent": "main"
}
```

**获取用户ID**：`openclaw channels status`

### systemd服务（推荐）

长期运行监控脚本，确保Gateway重启后能自动检测：

```bash
# 创建systemd服务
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

# 启动服务
sudo systemctl daemon-reload
sudo systemctl enable gateway-resume.service
sudo systemctl start gateway-resume.service
```

---

## 工作原理

```
Gateway重启 → 监控脚本检测（30秒间隔）
→ openclaw agent命令通知Agent（--reply-account确保发送成功）
→ Agent自动唤醒 → 读MEMORY.md待办
→ 自动继续执行待办任务 → 更新MEMORY.md
→ 发送汇报消息给用户
```

---

## 核心优势

| 特性 | 说明 |
|------|------|
| **通用** | 所有OpenClaw用户可用（飞书/Telegram/Slack） |
| **独立** | 不依赖特定skill（openclaw agent内置） |
| **简单** | 用户只需配置3个参数 |
| **可靠** | 经过实际验证，完整流程测试通过 |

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