#!/bin/bash
# Gateway Resume测试脚本
# 版本：1.0.0

set -e

echo "========================================"
echo "Gateway断点续跑监控脚本 - 测试验证"
echo "========================================"

# 1. 检查监控脚本是否存在
SCRIPT=~/.openclaw/scripts/gateway_resume_monitor.py

if [ -f "$SCRIPT" ]; then
    echo "✅ 监控脚本存在: $SCRIPT"
else
    echo "❌ 监控脚本不存在"
    echo "请先运行 INSTALL.sh 安装"
    exit 1
fi

# 2. 检查配置文件
CONFIG=~/.openclaw/config/gateway_resume_config.json

if [ -f "$CONFIG" ]; then
    echo "✅ 配置文件存在: $CONFIG"
    
    # 检查notify_target是否配置
    TARGET=$(cat "$CONFIG" | grep "notify_target" | cut -d'"' -f4)
    
    if [ -z "$TARGET" ] || [ "$TARGET" = "" ]; then
        echo "❌ notify_target未配置"
        echo ""
        echo "请编辑配置文件设置你的用户ID："
        echo "  vi ~/.openclaw/config/gateway_resume_config.json"
        echo ""
        echo "示例："
        echo '  "notify_target": "user:ou_xxx"'
        exit 1
    else
        echo "✅ notify_target已配置: $TARGET"
    fi
else
    echo "❌ 配置文件不存在"
    exit 1
fi

# 3. 测试Gateway状态
echo ""
echo "========================================"
echo "检查Gateway状态..."
echo "========================================"

if openclaw gateway status | grep -q "running"; then
    GATEWAY_PID=$(pgrep -f "openclaw.*gateway.*--port")
    echo "✅ Gateway运行正常 (PID: $GATEWAY_PID)"
else
    echo "⚠️  Gateway未运行"
    echo "启动Gateway: openclaw gateway start"
fi

# 4. 测试openclaw agent命令（核心测试）
echo ""
echo "========================================"
echo "测试openclaw agent命令..."
echo "========================================"

CHANNEL=$(cat "$CONFIG" | grep "notify_channel" | cut -d'"' -f4)
AGENT=$(cat "$CONFIG" | grep "notify_agent" | cut -d'"' -f4)

echo "执行命令:"
echo "  openclaw agent --agent $AGENT --message '测试消息' --deliver --reply-channel $CHANNEL --reply-to $TARGET"
echo ""

if timeout 60 openclaw agent --agent "$AGENT" --message "Gateway断点续跑测试消息" --deliver --reply-channel "$CHANNEL" --reply-to "$TARGET"; then
    echo "✅ openclaw agent命令执行成功"
    echo ""
    echo "你应该收到了一条飞书消息（Agent的测试回复）"
    echo "如果收到了，说明通知机制正常工作"
else
    echo "❌ openclaw agent命令执行失败"
    echo "请检查："
    echo "  1. notify_target是否正确"
    echo "  2. 消息通道是否正常（openclaw channels status）"
fi

# 5. 测试监控脚本启动
echo ""
echo "========================================"
echo "测试监控脚本启动..."
echo "========================================"

# 启动监控脚本（后台运行，5秒后停止）
python3 "$SCRIPT" &
MONITOR_PID=$!

sleep 5

if ps -p $MONITOR_PID > /dev/null; then
    echo "✅ 监控脚本启动成功 (PID: $MONITOR_PID)"
    
    # 检查状态文件是否创建
    STATE_FILE=~/.openclaw/.gateway-resume-state.json
    if [ -f "$STATE_FILE" ]; then
        echo "✅ 状态文件已创建: $STATE_FILE"
        echo "内容:"
        cat "$STATE_FILE"
    else
        echo "⚠️  状态文件未创建（首次运行可能需要等待）"
    fi
    
    # 停止测试脚本
    kill $MONITOR_PID 2>/dev/null
    echo "✅ 测试脚本已停止"
else
    echo "❌ 监控脚本启动失败"
fi

echo ""
echo "========================================"
echo "✅ 基础测试完成"
echo "========================================"
echo ""
echo "下一步："
echo "  1. 配置MEMORY.md待办格式（见SKILL.md）"
echo "  2. 配置AGENTS.md AI行为规范（见SKILL.md）"
echo "  3. 启动监控脚本长期运行:"
echo "     python3 ~/.openclaw/scripts/gateway_resume_monitor.py"
echo ""
echo "完整测试：重启Gateway验证自动唤醒"
echo "  openclaw gateway restart"
echo ""