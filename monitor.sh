#!/bin/bash
# 实时监控脚本 - gujinchengpa 项目
# 用法: ./monitor.sh  或  watch -n 2 ./monitor.sh

echo "========== $(date '+%Y-%m-%d %H:%M:%S') =========="
echo ""

echo "【1】后端 API 状态"
curl -s -o /dev/null -w "  HTTP %{http_code} | 响应 %{time_total}s\n" http://localhost:8000/ 2>/dev/null || echo "  无法连接"

echo ""
echo "【2】GPU 显存"
nvidia-smi --query-gpu=memory.used,memory.total,utilization.gpu --format=csv,noheader,nounits 2>/dev/null | \
  awk -F', ' '{printf "  已用: %s MiB / %s MiB | 利用率: %s%%\n", $1, $2, $3}' || echo "  无 GPU"

echo ""
echo "【3】后端进程"
pgrep -af "uvicorn app.main" 2>/dev/null | grep -v grep | head -1 | awk '{print "  PID " $1 " (运行中)"}' || echo "  未运行"

echo ""
echo "【4】后端日志 (最近 3 行)"
tail -3 backend/backend.log 2>/dev/null | sed 's/^/  /' || echo "  无日志"
