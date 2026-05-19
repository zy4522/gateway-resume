# Gateway Resume配置说明

## 必须配置的参数（只有3个）

```json
{
  "notify_channel": "feishu",     // 你的消息通道（feishu/telegram/slack）
  "notify_target": "user:xxx",     // 你的用户ID（必须填写）
  "notify_agent": "main"           // Agent账号（默认main）
}
```

---

## 如何获取你的用户ID

### Feishu（飞书）
```bash
openclaw channels status
# 输出中找到你的open_id（格式：ou_xxx）
```

### Telegram
```bash
# 与你的bot对话，访问：
https://api.telegram.org/bot<TOKEN>/getUpdates
# 找到chat.id
```

### Slack
```bash
openclaw channels status
# 输出中找到你的user_id（格式：Uxxx）
```

---

## 配置示例

### Feishu用户
```json
{
  "notify_channel": "feishu",
  "notify_target": "user:ou_c3d09f8f422d30553eced152d3201c6a",
  "notify_agent": "main"
}
```

### Telegram用户
```json
{
  "notify_channel": "telegram",
  "notify_target": "user:12345678",
  "notify_agent": "main"
}
```

### Slack用户
```json
{
  "notify_channel": "slack",
  "notify_target": "user:U12345678",
  "notify_agent": "main"
}
```

---

## 测试配置

配置完成后，运行测试脚本验证：

```bash
bash ~/.openclaw/skills/gateway-resume/scripts/TEST.sh
```