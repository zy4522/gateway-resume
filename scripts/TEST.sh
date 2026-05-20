#!/bin/bash
# Gateway Resume测试脚本 / Test Script
# 版本 / Version: 1.0.0

set -e

echo "========================================"
echo "Gateway断点续跑监控脚本 - 测试验证"
echo "Gateway Resume Monitor - Test Verification"
echo "========================================"

# 1. 检查监控脚本是否存在 / Check monitor script
SCRIPT=~/.openclaw/scripts/gateway_resume_monitor.py

if [ -f "$SCRIPT" ]; then
    echo "✅ 监控脚本存在 / Monitor exists: $SCRIPT"
else
    echo "❌ 监控脚本不存在 / Monitor not found"
    echo "请先运行 INSTALL.sh 安装 / Please run INSTALL.sh first"
    exit 1
fi

# 2. 检查配置文件 / Check config
CONFIG=~/.openclaw/config/gateway_resume_config.json

if [ -f "$CONFIG" ]; then
    echo "✅ 配置文件存在 / Config exists: $CONFIG"
    
    # 检查notify_target是否配置 / Check notify_target
    TARGET=$(cat "$CONFIG" | grep "notify_target" | cut -d'"' -f4)
    
    if [ -z "$TARGET" ] || [ "$TARGET" = "" ]; then
        echo "❌ notify_target未配置 / notify_target not set"
        echo ""
        echo "请编辑配置文件设置你的用户ID："
        echo "Please edit config to set your user ID："
        echo "  vi ~/.openclaw/config/gateway_resume_config.json"
        echo ""
        echo "示例 / Example："
        echo '  "notify_target": "user:ou_xxx"'
        exit 1
    else
        echo "✅ notify_target已配置 / notify_target set: $TARGET"
    fi
else
    echo "❌ 配置文件不存在 / Config not found"
    exit 1
fi

# 3. 测试Gateway状态 / Test Gateway status
echo ""
echo "========================================"
echo "检查Gateway状态 / Checking Gateway..."
echo "========================================"

if openclaw gateway status | grep -q "running"; then
    GATEWAY_PID=$(pgrep -f "openclaw.*gateway.*--port")
    echo "✅ Gateway运行正常 (PID: $GATEWAY_PID)"
else
    echo "⚠️  Gateway未运行 / Gateway not running"
    echo "启动Gateway / Start Gateway: openclaw gateway start"
fi

# 4. 测试openclaw agent命令（核心测试 / Core test）
echo ""
echo "========================================"
echo "测试openclaw agent命令 / Testing agent command..."
echo "========================================"

CHANNEL=$(cat "$CONFIG" | grep "notify_channel" | cut -d'"' -f4)
AGENT=$(cat "$CONFIG" | grep "notify_agent" | cut -d'"' -f4)

echo "执行命令 / Running command:"
echo "  openclaw agent --agent $AGENT --message '测试消息' --deliver --reply-channel $CHANNEL --reply-to $TARGET"
echo ""

if timeout 60 openclaw agent --agent "$AGENT" --message "Gateway断点续跑测试消息 / Gateway Resume test message" --deliver --reply-channel "$CHANNEL" --reply-to "$TARGET"; then
    echo "✅ openclaw agent命令执行成功 / Command succeeded"
    echo ""
    echo "你应该收到了一条飞书消息（Agent的测试回复）"
    echo "You should receive a test message from the Agent"
    echo "如果收到了，说明通知机制正常工作"
    echo "If received, the notification mechanism works"
else
    echo "❌ openclaw agent命令执行失败 / Command failed"
    echo "请检查 / Please check："
    echo "  1. notify_target是否正确 / Is notify_target correct?"
    echo "  2. 消息通道是否正常 / Is channel OK? (openclaw channels status)"
fi

# 5. 测试监控脚本启动 / Test monitor startup
echo ""
echo "========================================"
echo "测试监控脚本启动 / Testing monitor startup..."
echo "========================================"

# 启动监控脚本（后台运行，5秒后停止 / Start in background, stop after 5s）
python3 "$SCRIPT" &
MONITOR_PID=$!

sleep 5

if ps -p $MONITOR_PID > /dev/null; then
    echo "✅ 监控脚本启动成功 (PID: $MONITOR_PID) / Monitor started"
    
    # 检查状态文件是否创建 / Check state file
    STATE_FILE=~/.openclaw/.gateway-resume-state.json
    if [ -f "$STATE_FILE" ]; then
        echo "✅ 状态文件已创建 / State file created: $STATE_FILE"
        echo "内容 / Content:"
        cat "$STATE_FILE"
    else
        echo "⚠️  状态文件未创建（首次运行可能需要等待）"
        echo "⚠️  State file not created (may need to wait on first run)"
    fi
    
    # 停止测试脚本 / Stop test script
    kill $MONITOR_PID 2>/dev/null
    echo "✅ 测试脚本已停止 / Test script stopped"
else
    echo "❌ 监控脚本启动失败 / Monitor startup failed"
fi

echo ""
echo "========================================"
echo "✅ 基础测试完成 / Basic tests complete"
echo "========================================"
echo ""
echo "下一步 / Next steps："
echo "  1. 配置MEMORY.md待办格式（见SKILL.md）"
echo "     Configure MEMORY.md todo format (see SKILL.md)"
echo "  2. 配置AGENTS.md AI行为规范（见SKILL.md）"
echo "     Configure AGENTS.md AI behavior (see SKILL.md)"
echo "  3. 启动监控脚本长期运行:"
echo "     Start monitor for long-running:"
echo "     python3 ~/.openclaw/scripts/gateway_resume_monitor.py"
echo ""
echo "完整测试：重启Gateway验证自动唤醒"
echo "Full test: Restart Gateway to verify auto-wakeup"
echo "  openclaw gateway restart"
echo ""
