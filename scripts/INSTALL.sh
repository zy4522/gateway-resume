#!/bin/bash
# Gateway Resume一键安装脚本
# 版本：1.0.0 | 作者：OpenClaw社区

set -e

echo "========================================"
echo "Gateway断点续跑监控脚本 - 一键安装"
echo "========================================"

# 1. 检查OpenClaw是否安装
if ! command -v openclaw &> /dev/null; then
    echo "❌ OpenClaw未安装，请先安装OpenClaw"
    exit 1
fi

echo "✅ OpenClaw已安装"

# 2. 创建必要目录
mkdir -p ~/.openclaw/scripts
mkdir -p ~/.openclaw/config
mkdir -p ~/.openclaw/workspace

echo "✅ 目录结构已准备"

# 3. 复制监控脚本到标准位置
SCRIPT_SOURCE="$(dirname "$0")/gateway_resume_monitor.py"
SCRIPT_TARGET=~/.openclaw/scripts/gateway_resume_monitor.py

if [ -f "$SCRIPT_SOURCE" ]; then
    cp "$SCRIPT_SOURCE" "$SCRIPT_TARGET"
    chmod +x "$SCRIPT_TARGET"
    echo "✅ 监控脚本已安装: $SCRIPT_TARGET"
else
    echo "❌ 监控脚本源文件不存在"
    echo "请从ClawHub或GitHub下载完整skill"
    exit 1
fi

# 4. 复制配置文件
CONFIG_SOURCE="$(dirname "$0")/gateway_resume_config.json"
CONFIG_TARGET=~/.openclaw/config/gateway_resume_config.json

if [ -f "$CONFIG_SOURCE" ]; then
    cp "$CONFIG_SOURCE" "$CONFIG_TARGET"
    echo "✅ 配置文件已安装: $CONFIG_TARGET"
else
    # 创建默认配置
    cat > "$CONFIG_TARGET" << 'EOF'
{
  "notify_channel": "feishu",
  "notify_target": "",
  "notify_agent": "main"
}
EOF
    echo "✅ 默认配置已创建: $CONFIG_TARGET"
fi

# 5. 提示用户配置
echo ""
echo "========================================"
echo "⚠️  下一步：配置用户ID（必须）"
echo "========================================"
echo ""
echo "请编辑配置文件："
echo "  vi ~/.openclaw/config/gateway_resume_config.json"
echo ""
echo "设置 notify_target（你的用户ID）："
echo "  - Feishu: \"user:ou_xxx\""
echo "  - Telegram: \"user:12345678\""
echo "  - Slack: \"user:Uxxx\""
echo ""
echo "获取用户ID方法："
echo "  openclaw channels status"
echo ""

# 6. 运行测试脚本
echo "========================================"
echo "测试监控脚本..."
echo "========================================"

bash "$(dirname "$0")/TEST.sh"

echo ""
echo "========================================"
echo "✅ 安装完成！"
echo "========================================"
echo ""
echo "启动监控脚本："
echo "  python3 ~/.openclaw/scripts/gateway_resume_monitor.py"
echo ""
echo "或配置systemd服务（长期运行）："
echo "  bash $(dirname "$0")/INSTALL_SERVICE.sh"
echo ""