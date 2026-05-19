#!/usr/bin/env python3
"""
Gateway Resume Monitor - Gateway断点续跑监控脚本

功能：
- 监控Gateway进程状态
- 检测重启后自动通知Agent
- 使用openclaw agent命令（通用，所有用户可用）

配置：
编辑 ~/.openclaw/config/gateway_resume_config.json

启动：
python3 ~/.openclaw/scripts/gateway_resume_monitor.py

作者：OpenClaw社区 | 版本：1.0.0 | 日期：2026-05-18
"""

import json
import os
import time
import subprocess
from datetime import datetime
from pathlib import Path

# ===== 标准路径（使用OpenClaw标准位置）=====
STATE_FILE = Path.home() / ".openclaw" / ".gateway-resume-state.json"
MEMORY_FILE = Path.home() / ".openclaw" / "workspace" / "MEMORY.md"
CONFIG_FILE = Path.home() / ".openclaw" / "config" / "gateway_resume_config.json"
CHECK_INTERVAL = 30  # 30秒检查一次

# ===== 默认配置 =====
DEFAULT_CONFIG = {
    "notify_channel": "feishu",       # 用户的消息通道
    "notify_target": "",               # 用户ID（必须填写）
    "notify_agent": "main"             # Agent账号ID
}


# ===== 配置管理 =====
def load_config():
    """加载配置文件"""
    if CONFIG_FILE.exists():
        with open(CONFIG_FILE) as f:
            return json.load(f)
    else:
        # 创建默认配置
        CONFIG_FILE.parent.mkdir(parents=True, exist_ok=True)
        with open(CONFIG_FILE, 'w') as f:
            json.dump(DEFAULT_CONFIG, f, indent=2, ensure_ascii=False)
        print(f"[INFO] 已创建配置文件: {CONFIG_FILE}")
        print("[INFO] 请编辑配置文件，设置 notify_target（你的用户ID）")
        return DEFAULT_CONFIG


# ===== 状态管理 =====
def load_state():
    """加载状态文件（继承标准位置）"""
    if STATE_FILE.exists():
        with open(STATE_FILE) as f:
            return json.load(f)
    return {"last_pid": None, "last_start_time": None}


def save_state(state):
    """保存状态文件"""
    STATE_FILE.parent.mkdir(parents=True, exist_ok=True)
    with open(STATE_FILE, 'w') as f:
        json.dump(state, f, indent=2)


# ===== Gateway监控 =====
def get_gateway_pid():
    """获取Gateway主进程PID（严格匹配node进程）"""
    try:
        result = subprocess.run(
            ["pgrep", "-f", "openclaw.*gateway.*--port"],
            capture_output=True, text=True, timeout=5
        )
        if result.returncode == 0:
            pids = result.stdout.strip().split('\n')
            # 严格验证：必须是node进程，且cmdline包含dist/index.js
            for pid in pids:
                if pid.strip():
                    pid_int = int(pid.strip())
                    try:
                        with open(f"/proc/{pid_int}/comm", 'r') as f:
                            comm = f.read().strip()
                        # Gateway主进程必须是node
                        if comm != 'node':
                            continue
                        # cmdline必须包含dist/index.js（排除监控脚本自身）
                        with open(f"/proc/{pid_int}/cmdline", 'r') as f:
                            cmdline = f.read()
                        if 'dist/index.js' in cmdline and 'gateway' in cmdline and '--port' in cmdline:
                            return pid_int
                    except (FileNotFoundError, PermissionError):
                        continue
    except Exception as e:
        print(f"[ERROR] 获取Gateway PID失败: {e}")
    return None


def get_process_start_time(pid):
    """获取进程启动时间（Unix时间戳）"""
    try:
        with open(f"/proc/{pid}/stat", 'r') as f:
            stat = f.read().split()
            starttime_ticks = int(stat[21])
            # 获取系统clock ticks
            result = subprocess.run(
                ["getconf", "CLK_TCK"],
                capture_output=True, text=True, timeout=5
            )
            ticks_per_sec = int(result.stdout.strip())
            # 获取系统启动时间
            with open("/proc/stat", 'r') as f:
                for line in f:
                    if line.startswith('btime'):
                        boot_time = int(line.split()[1])
                        break
            return boot_time + starttime_ticks / ticks_per_sec
    except Exception as e:
        print(f"[ERROR] 获取进程启动时间失败: {e}")
    return None


# ===== MEMORY.md解析 =====
def read_memory_todos():
    """解析MEMORY.md待办任务"""
    import re
    
    if not MEMORY_FILE.exists():
        return None
    
    content = MEMORY_FILE.read_text(encoding='utf-8')
    
    # 查找待办部分
    todo_match = re.search(r'## 待办\s*\n(.*?)\n---', content, re.DOTALL)
    if not todo_match:
        todo_match = re.search(r'## 待办\s*\n(.*?)(?=##|$)', content, re.DOTALL)
    
    if not todo_match:
        return None
    
    todo_section = todo_match.group(1)
    
    # 检查是否为空
    if re.search(r'\*（无待办任务）\*', todo_section) or not todo_section.strip():
        return None
    
    # 解析任务块
    task_pattern = r'### 任务[：:]\s*(.+?)\n\n(.*?)\n\*\*当前进度\*\*[：:]\s*(.+?)\n\*\*上下文\*\*[：:]\s*(.+?)(?=\n### 任务|\n---|\n##|$)'
    
    tasks = []
    for match in re.finditer(task_pattern, todo_section, re.DOTALL):
        task_name = match.group(1).strip()
        steps_section = match.group(2).strip()
        current_progress = match.group(3).strip()
        
        pending_count = len([l for l in steps_section.split('\n') if '[ ]' in l])
        
        tasks.append({
            "name": task_name,
            "pending_count": pending_count,
            "progress": current_progress
        })
    
    return tasks if tasks else None


# ===== 通知Agent =====
def notify_agent(message, config):
    """
    使用openclaw agent命令通知Agent（通用，所有用户可用）
    """
    try:
        channel = config.get("notify_channel", "feishu")
        target = config.get("notify_target", "")
        agent = config.get("notify_agent", "main")
        
        if not target:
            print("[WARN] 未配置notify_target，无法发送通知")
            return False
        
        # 构造命令（使用--reply-account指定正确的飞书账号）
        cmd = [
            "openclaw", "agent",
            "--agent", agent,
            "--message", message,
            "--deliver",
            "--reply-channel", channel,
            "--reply-account", agent,  # 使用agent对应的飞书账号
            "--reply-to", target
        ]
        
        print(f"[DEBUG] 执行命令: {cmd}")
        result = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
        
        print(f"[DEBUG] 返回码: {result.returncode}")
        print(f"[DEBUG] 输出: {result.stdout[:200]}")
        print(f"[DEBUG] 错误: {result.stderr[:200]}")
        
        if result.returncode == 0:
            print(f"[OK] Agent通知已发送")
            return True
        else:
            print(f"[ERROR] Agent通知失败: {result.stderr[:200]}")
            return False
    
    except Exception as e:
        print(f"[ERROR] Agent通知异常: {e}")
        return False


# ===== 主循环 =====
def main():
    """主循环：监控Gateway状态"""
    print(f"[{datetime.now()}] 启动Gateway断点续跑监控...")
    
    # 加载配置
    config = load_config()
    print(f"通知通道: {config.get('notify_channel', 'feishu')}")
    print(f"通知目标: {config.get('notify_target', '(未配置)')}")
    print(f"Agent账号: {config.get('notify_agent', 'main')}")
    
    # 首次运行，记录当前状态
    pid = get_gateway_pid()
    if pid:
        start_time = get_process_start_time(pid)
        if start_time:
            state = load_state()
            state["last_pid"] = pid
            state["last_start_time"] = start_time
            state["last_check"] = datetime.now().isoformat()
            save_state(state)
            uptime = time.time() - start_time
            print(f"Gateway PID: {pid}, 运行时间: {uptime:.0f}秒")
    
    # 主循环
    while True:
        time.sleep(CHECK_INTERVAL)
        
        current_pid = get_gateway_pid()
        
        if current_pid is None:
            # Gateway停止，等待重启
            continue
        
        current_start_time = get_process_start_time(current_pid)
        state = load_state()
        
        # 检测重启：PID变化或启动时间变化
        last_pid = state.get("last_pid")
        last_start_time = state.get("last_start_time")
        
        if last_pid != current_pid or (
            last_start_time and current_start_time and 
            abs(last_start_time - current_start_time) > 10
        ):
            uptime = time.time() - current_start_time if current_start_time else 0
            print(f"[{datetime.now()}] ⚠️ 检测到Gateway重启！PID: {current_pid}, 运行时间: {uptime:.0f}秒")
            
            # 读取待办任务
            tasks = read_memory_todos()
            
            if tasks:
                # 有待办任务
                task = tasks[0]  # 取第一个任务
                message = f"Gateway已重启，任务「{task['name']}」检测到{task['pending_count']}个待办步骤，当前进度：{task['progress']}，请读取MEMORY.md待办并继续执行"
                notify_agent(message, config)
            else:
                # 无待办任务
                message = "Gateway已重启，没有检测到待办任务，请读取MEMORY.md确认"
                notify_agent(message, config)
            
            # 更新状态
            state["last_pid"] = current_pid
            state["last_start_time"] = current_start_time
            state["last_restart"] = datetime.now().isoformat()
            state["last_check"] = datetime.now().isoformat()
            save_state(state)


if __name__ == "__main__":
    main()