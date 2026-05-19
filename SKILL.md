# Gateway Resume Skill

> Gateway断点续跑 - AI自动唤醒并继续执行

**版本**: 1.0.0 | **发布日期**: 2026-05-18 | **作者**: OpenClaw社区

---

## 功能说明

Gateway重启后，监控脚本检测重启并通过`openclaw agent`命令通知Agent，Agent自动唤醒并读取MEMORY.md待办任务，继续执行重启前的工作。

**核心优势**：
- ✅ **通用** - 使用openclaw agent命令，所有OpenClaw用户可用
- ✅ **独立** - 不依赖特定skill（如feishu-agent-send）
- ✅ **简单** - 用户只需配置3个参数

---

## 安装步骤

### 步骤1：一键安装

```bash
# 从ClawHub安装（推荐）
openclaw skills install gateway-resume

# 或从GitHub下载
git clone https://github.com/openclaw/skills.git
cd skills/gateway-resume/scripts
bash INSTALL.sh
```

### 步骤2：配置用户ID（必须）

编辑配置文件：`~/.openclaw/config/gateway_resume_config.json`

```json
{
  "notify_channel": "feishu",        // 你的消息通道
  "notify_target": "user:ou_xxx",    // 你的用户ID（必须填写）
  "notify_agent": "main"             // Agent账号
}
```

**获取用户ID**：
```bash
openclaw channels status
# 输出中找到你的用户ID
```

### 步骤3：配置MEMORY.md待办格式

在MEMORY.md使用标准待办格式：

```markdown
## 待办

### 任务：[任务名称]

- [x] 1. [已完成步骤]
- [ ] 2. [待执行步骤]

**当前进度**：[当前状态]
**上下文**：[关键信息]
```

### 步骤4：配置AGENTS.md AI行为规范

在AGENTS.md添加：

```markdown
## Gateway断点续跑

### 触发条件
收到"Gateway已重启，任务XXX检测到N个待办步骤"消息

### 执行流程
1. 读取MEMORY.md待办任务
2. 汇报进度
3. 按当前进度继续执行
4. 完成后删除MEMORY.md待办块
```

### 步骤5：启动监控脚本

```bash
python3 ~/.openclaw/scripts/gateway_resume_monitor.py

# 或配置systemd长期运行（见INSTALL_SERVICE.sh）
```

---

## 测试验证

运行测试脚本：

```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```

测试内容：
1. ✅ 监控脚本能否启动
2. ✅ 配置文件是否正确
3. ✅ openclaw agent命令能否发送消息
4. ✅ Gateway状态是否正常

---

## 工作流程

```
Gateway重启
→ 监控脚本检测（30秒间隔）
→ 调用：openclaw agent --agent main --message "Gateway已重启..."
→ Agent收到消息并自动唤醒
→ Agent读MEMORY.md待办
→ Agent继续执行（从当前进度，不从头开始）
→ 完成后删除MEMORY.md待办块
```

---

## 核心机制

**使用openclaw agent命令（通用）**：

```bash
openclaw agent --agent main --message "Gateway已重启，请读MEMORY.md待办" --deliver --reply-channel feishu --reply-to user:ou_xxx
```

**关键参数**：
| 参数 | 说明 |
|------|------|
| `--agent main` | 指定Agent账号（直接触发，不需要用户发送消息） |
| `--message` | Agent收到的消息内容 |
| `--deliver` | 让Agent回复发送到指定通道 |
| `--reply-channel` | 用户的消息通道（feishu/telegram/slack） |
| `--reply-to` | 用户ID |

---

## 与feishu-agent-send的区别

| 方案 | 适用用户 | 依赖 |
|------|----------|------|
| **openclaw agent（推荐）** | ✅ 所有OpenClaw用户 | ❌ 无需额外skill |
| **feishu-agent-send** | ⚠️ 仅飞书用户 | ✅ 需安装skill |

---

## 文件结构

```
gateway-resume/
├── SKILL.md                              # AI行为规范
├── README.md                             # 安装指南
├── CHANGELOG.md                          # 版本记录
└── scripts/
    ├── gateway_resume_monitor.py         # 监控脚本（核心）
    ├── gateway_resume_config.json        # 配置模板
    ├── CONFIG_GUIDE.md                   # 配置说明
    ├── INSTALL.sh                        # 一键安装
    └── TEST.sh                           # 测试脚本
```

---

## 状态文件说明

**标准位置**：`~/.openclaw/.gateway-resume-state.json`

**内容**：
```json
{
  "last_pid": 4083494,
  "last_start_time": 1779094422.04,
  "last_check": "2026-05-18T16:57:05.586644"
}
```

**说明**：
- 使用OpenClaw标准路径
- 首次不存在时自动创建
- 继承系统状态，向后兼容

---

## 故障排查

### Q: Agent没有收到消息？

**检查**：
1. notify_target是否正确配置？
2. openclaw channels status是否正常？
3. 运行TEST.sh测试openclaw agent命令

### Q: 监控脚本没有检测到重启？

**检查**：
1. 监控脚本是否运行？（ps aux | grep gateway_resume_monitor）
2. Gateway是否重启？（openclaw gateway status）
3. 状态文件是否更新？（cat ~/.openclaw/.gateway-resume-state.json）

---

## 许可

MIT License - 自由使用、修改、分发