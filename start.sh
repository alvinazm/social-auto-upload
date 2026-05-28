#!/bin/bash
# 启动脚本 - social-auto-upload

set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$PROJECT_DIR"

echo "==> 检查并安装 Python 依赖..."
pip3 install -r requirements.txt -q 2>/dev/null || true
pip3 install flask-cors playwright patchright opencv-python-headless segno -q 2>/dev/null || true

echo "==> 安装 Playwright Chromium 浏览器..."
playwright install chromium 2>/dev/null || python3 -m playwright install chromium 2>/dev/null || true

echo "==> 创建必要的目录..."
mkdir -p "$PROJECT_DIR/videoFile"

echo "==> 初始化数据库..."
if [ ! -s "$PROJECT_DIR/db/database.db" ]; then
    if [ -f "$PROJECT_DIR/database.db" ]; then
        cp "$PROJECT_DIR/database.db" "$PROJECT_DIR/db/database.db"
    else
        python3 "$PROJECT_DIR/db/createTable.py"
    fi
fi

echo "==> 启动后端服务 (http://localhost:5409) ..."
python3 sau_backend.py &
BACKEND_PID=$!

echo "==> 启动前端服务 (http://localhost:5173) ..."
cd sau_frontend && npm run dev &
FRONTEND_PID=$!

echo ""
echo "服务已启动:"
echo "  后端: http://localhost:5409"
echo "  前端: http://localhost:5173"
echo ""
echo "按 Ctrl+C 停止所有服务"

trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null; exit 0" INT TERM

wait