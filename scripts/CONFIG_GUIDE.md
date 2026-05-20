# Gateway Resume配置说明 / Configuration Guide

## 必须配置的参数（只有3个）/ Required Parameters (3 only)

```json
{
  "notify_channel": "feishu",     // 消息通道 / channel（feishu/telegram/slack）
  "notify_target": "user:xxx",    // 用户ID（必须填写 / required）
  "notify_agent": "main"          // Agent账号（默认main / default）
}
```

---

## 如何获取你的用户ID / How to Get Your User ID

### Feishu（飞书）
```bash
openclaw channels status
# 输出中找到你的open_id（格式：ou_xxx）
# Find your open_id in the output (format: ou_xxx)
```

### Telegram
```bash
# 与你的bot对话，访问 / Chat with your bot:
https://api.telegram.org/bot<TOKEN>/getUpdates
# 找到chat.id / find chat.id
```

### Slack
```bash
openclaw channels status
# 输出中找到你的user_id（格式：Uxxx）
# Find your user_id in the output (format: Uxxx)
```

---

## 配置示例 / Examples

### Feishu用户 / Feishu User
```json
{
  "notify_channel": "feishu",
  "notify_target": "user:ou_c3d09f8f422d30553eced152d3201c6a",
  "notify_agent": "main"
}
```

### Telegram用户 / Telegram User
```json
{
  "notify_channel": "telegram",
  "notify_target": "user:12345678",
  "notify_agent": "main"
}
```

### Slack用户 / Slack User
```json
{
  "notify_channel": "slack",
  "notify_target": "user:U12345678",
  "notify_agent": "main"
}
```

---

## 测试配置 / Test Your Config

配置完成后，运行测试脚本验证：

After configuration, run the test script:

```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```