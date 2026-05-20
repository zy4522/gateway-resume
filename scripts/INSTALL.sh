#!/bin/bash
# Gateway Resume一键安装脚本 / One-click Install Script
# 版本 / Version: 1.0.0 | 作者 / Author: OpenClaw Community

set -e

echo "========================================"
echo "Gateway断点续跑监控脚本 - 一键安装"
echo "Gateway Resume Monitor - One-click Install"
echo "========================================"

# 1. 检查OpenClaw是否安装 / Check OpenClaw
if ! command -v openclaw &> /dev/null; then
    echo "❌ OpenClaw未安装，请先安装OpenClaw"
    echo "❌ OpenClaw not installed. Please install OpenClaw first."
    exit 1
fi

echo "✅ OpenClaw已安装 / OpenClaw installed"

# 2. 创建必要目录 / Create directories
mkdir -p ~/.openclaw/scripts
mkdir -p ~/.openclaw/config
mkdir -p ~/.openclaw/workspace

echo "✅ 目录结构已准备 / Directories ready"

# 3. 复制监控脚本到标准位置 / Copy monitor script
SCRIPT_SOURCE="$(dirname "$0")/gateway_resume_monitor.py"
SCRIPT_TARGET=~/.openclaw/scripts/gateway_resume_monitor.py

if [ -f "$SCRIPT_SOURCE" ]; then
    cp "$SCRIPT_SOURCE" "$SCRIPT_TARGET"
    chmod +x "$SCRIPT_TARGET"
    echo "✅ 监控脚本已安装 / Monitor installed: $SCRIPT_TARGET"
else
    echo "❌ 监控脚本源文件不存在 / Monitor source not found"
    echo "请从ClawHub或GitHub下载完整skill / Please download from ClawHub or GitHub"
    exit 1
fi

# 4. 复制配置文件 / Copy config file
CONFIG_SOURCE="$(dirname "$0")/gateway_resume_config.json"
CONFIG_TARGET=~/.openclaw/config/gateway_resume_config.json

if [ -f "$CONFIG_SOURCE" ]; then
    cp "$CONFIG_SOURCE" "$CONFIG_TARGET"
    echo "✅ 配置文件已安装 / Config installed: $CONFIG_TARGET"
else
    # 创建默认配置 / Create default config
    cat > "$CONFIG_TARGET" << 'EOF'
{
  "notify_channel": "feishu",
  "notify_target": "",
  "notify_agent": "main"
}
EOF
    echo "✅ 默认配置已创建 / Default config created: $CONFIG_TARGET"
fi

# 5. 提示用户配置 / Prompt user to configure
echo ""
echo "========================================"
echo "⚠️  下一步：配置用户ID（必须 / Required）"
echo "========================================"
echo ""
echo "请编辑配置文件 / Please edit config file："
echo "  vi ~/.openclaw/config/gateway_resume_config.json"
echo ""
echo "设置 notify_target（你的用户ID / your user ID）："
echo "  - Feishu: \"user:ou_xxx\""
echo "  - Telegram: \"user:12345678\""
echo "  - Slack: \"user:Uxxx\""
echo ""
echo "获取用户ID方法 / How to get user ID："
echo "  openclaw channels status"
echo ""

# 6. 运行测试脚本 / Run test script
echo "========================================"
echo "测试监控脚本 / Testing monitor..."
echo "========================================"

bash "$(dirname "$0")/TEST.sh"

echo ""
echo "========================================"
echo "✅ 安装完成！/ Install complete!"
echo "========================================"
echo ""
echo "启动监控脚本 / Start monitor："
echo "  python3 ~/.openclaw/scripts/gateway_resume_monitor.py"
echo ""
echo "或配置systemd服务（长期运行 / long-running）："
echo "  bash $(dirname "$0")/INSTALL_SERVICE.sh"
echo ""
