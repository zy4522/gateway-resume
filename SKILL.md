# Gateway Resume Skill

> Gateway断点续跑 / Resume on Reboot — AI自动唤醒并继续执行

**版本 / Version**: 1.0.0 | **发布日期 / Date**: 2026-05-18 | **作者 / Author**: OpenClaw Community

---

## 功能说明 / Overview

Gateway重启后，监控脚本检测重启并通过`openclaw agent`命令通知Agent，Agent自动唤醒并读取MEMORY.md待办任务，继续执行重启前的工作。

After Gateway reboots, the monitor detects it and notifies the Agent via `openclaw agent`. The Agent auto-wakes, reads MEMORY.md todos, and resumes pending work.

**核心优势 / Key Features**：
- ✅ **通用 / Universal** - 使用 openclaw agent，所有用户可用
- ✅ **独立 / Standalone** - 不依赖特定skill
- ✅ **简单 / Simple** - 用户只需配置3个参数

---

## 安装步骤 / Installation

### 步骤1：一键安装 / One-click Install

```bash
# 从ClawHub安装（推荐 / Recommended）
openclaw skills install gateway-resume

# 或从GitHub下载 / Download from GitHub
git clone https://github.com/openclaw/skills.git
cd skills/gateway-resume/scripts
bash INSTALL.sh
```

### 步骤2：配置用户ID（必须 / Required）

编辑配置文件 / Edit config：`~/.openclaw/config/gateway_resume_config.json`

```json
{
  "notify_channel": "feishu",        // 消息通道 / your channel
  "notify_target": "user:ou_xxx",    // 用户ID（必须填写 / required）
  "notify_agent": "main"             // Agent账号 / agent id
}
```

**获取用户ID / Get user ID**：
```bash
openclaw channels status
# 输出中找到你的用户ID / find your user ID
```

### 步骤3：配置MEMORY.md待办格式 / Todo Format

在MEMORY.md使用标准待办格式 / Use standard todo format：

```markdown
## 待办 / TODO

### 任务：[任务名称 / Task Name]

- [x] 1. [已完成步骤 / Done]
- [ ] 2. [待执行步骤 / Pending]

**当前进度 / Current Progress**：[当前状态 / status]
**上下文 / Context**：[关键信息 / key info]
```

### 步骤4：配置AGENTS.md AI行为规范 / AI Behavior Spec

在AGENTS.md添加 / Add to AGENTS.md：

```markdown
## Gateway断点续跑 / Resume on Reboot

### 触发条件 / Trigger
收到"Gateway已重启"消息 / Receive "Gateway restarted" message

### 执行流程 / Flow
1. 读取MEMORY.md待办任务 / Read MEMORY.md todos
2. 汇报进度 / Report progress
3. 按当前进度继续执行 / Resume from current progress
4. 完成后删除MEMORY.md待办块 / Delete todo block when done
```

### 步骤5：启动监控脚本 / Start Monitor

```bash
python3 ~/.openclaw/scripts/gateway_resume_monitor.py

# 或配置systemd长期运行 / Or configure systemd
```

---

## 测试验证 / Test

运行测试脚本 / Run test script：

```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```

测试内容 / Tests：
1. ✅ 监控脚本能否启动 / Monitor starts
2. ✅ 配置文件是否正确 / Config valid
3. ✅ openclaw agent命令能否发送消息 / Agent command works
4. ✅ Gateway状态是否正常 / Gateway status OK

---

## 工作流程 / Workflow

```
Gateway重启 / Reboot
→ 监控脚本检测（30秒间隔 / 30s poll）
→ 调用：openclaw agent --message "Gateway已重启..."
→ Agent收到消息并自动唤醒 / Agent auto-wakes
→ Agent读MEMORY.md待办 / Reads todos
→ Agent继续执行（从当前进度，不从头开始）/ Resumes
→ 完成后删除MEMORY.md待办块 / Deletes todo block
```

---

## 核心机制 / Core Mechanism

**使用openclaw agent命令（通用 / Universal）**：

```bash
openclaw agent --agent main --message "Gateway已重启，请读MEMORY.md待办" --deliver --reply-channel feishu --reply-to user:ou_xxx
```

**关键参数 / Key Parameters**：
| 参数 / Param | 说明 / Description |
|------|------|
| `--agent main` | 指定Agent账号 / Agent account |
| `--message` | Agent收到的消息内容 / Message content |
| `--deliver` | 让Agent回复发送到指定通道 / Deliver reply |
| `--reply-channel` | 用户的消息通道 / User's channel |
| `--reply-to` | 用户ID / User ID |

---

## 与feishu-agent-send的区别 / Comparison

| 方案 / Solution | 适用用户 / Users | 依赖 / Dependencies |
|------|----------|------|
| **openclaw agent（推荐 / Recommended）** | ✅ 所有OpenClaw用户 | ❌ 无需额外skill |
| **feishu-agent-send** | ⚠️ 仅飞书用户 | ✅ 需安装skill |

---

## 文件结构 / File Structure

```
gateway-resume/
├── SKILL.md                              # AI行为规范 / AI behavior spec
├── README.md                             # 安装指南 / Install guide
├── CHANGELOG.md                          # 版本记录 / Changelog
└── scripts/
    ├── gateway_resume_monitor.py         # 监控脚本（核心 / Core）
    ├── gateway_resume_config.json        # 配置模板 / Config template
    ├── CONFIG_GUIDE.md                   # 配置说明 / Config guide
    ├── INSTALL.sh                        # 一键安装 / One-click install
    └── TEST.sh                           # 测试脚本 / Test script
```

---

## 状态文件说明 / State File

**标准位置 / Standard path**：`~/.openclaw/.gateway-resume-state.json`

**内容 / Content**：
```json
{
  "last_pid": 4083494,
  "last_start_time": 1779094422.04,
  "last_check": "2026-05-18T16:57:05.586644"
}
```

**说明 / Notes**：
- 使用OpenClaw标准路径 / Uses OpenClaw standard path
- 首次不存在时自动创建 / Auto-created on first run
- 继承系统状态，向后兼容 / Inherits system state, backward compatible

---

## 故障排查 / Troubleshooting

### Q: Agent没有收到消息？/ Agent didn't receive message?

**检查 / Check**：
1. notify_target是否正确配置？/ Is notify_target configured?
2. openclaw channels status是否正常？/ Is channel status OK?
3. 运行TEST.sh测试 / Run TEST.sh

### Q: 监控脚本没有检测到重启？/ Monitor didn't detect reboot?

**检查 / Check**：
1. 监控脚本是否运行？/ Is monitor running?（ps aux | grep gateway_resume_monitor）
2. Gateway是否重启？/ Did Gateway reboot?（openclaw gateway status）
3. 状态文件是否更新？/ Is state file updated?（cat ~/.openclaw/.gateway-resume-state.json）

---

## 许可 / License

MIT License — 自由使用、修改、分发 / Free to use, modify, distribute.