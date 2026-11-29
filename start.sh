#!/bin/bash
# VTE - Multi-backend LLM API Gateway

set -e
cd -- "$(dirname -- "$0")"

echo "========================================"
echo "  VTE - Multi-backend LLM API Gateway"
echo "========================================"
echo

# 检测系统类型
detect_os() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    elif [[ -f /etc/debian_version ]]; then
        echo "debian"
    elif [[ -f /etc/redhat-release ]]; then
        echo "redhat"
    else
        echo "unknown"
    fi
}

OS_TYPE=$(detect_os)

# 检查 Go
if ! command -v go &> /dev/null; then
    echo "[提示] 未检测到 Go，正在自动安装..."
    case $OS_TYPE in
        macos)
            if command -v brew &> /dev/null; then
                brew install go
            else
                echo "[错误] 请先安装 Homebrew 或手动安装 Go: https://go.dev/dl/"
                exit 1
            fi
            ;;
        debian)
            sudo apt update
            sudo apt install -y golang-go
            ;;
        redhat)
            sudo yum install -y golang || sudo dnf install -y golang
            ;;
        *)
            echo "[错误] 无法自动安装，请手动安装 Go 1.26.11+: https://go.dev/dl/"
            exit 1
            ;;
    esac
    echo "[提示] Go 安装完成"
fi

# 检查 Node.js
if ! command -v node &> /dev/null; then
    echo "[提示] 未检测到 Node.js，正在自动安装..."
    case $OS_TYPE in
        macos)
            if command -v brew &> /dev/null; then
                brew install node
            else
                echo "[错误] 请先安装 Homebrew 或手动安装 Node.js: https://nodejs.org/"
                exit 1
            fi
            ;;
        debian)
            sudo apt update
            sudo apt install -y nodejs npm
            ;;
        redhat)
            sudo yum install -y nodejs npm || sudo dnf install -y nodejs npm
            ;;
        *)
            echo "[错误] 无法自动安装，请手动安装 Node.js 22.x（至少 22.18）或 24.11 及以上版本: https://nodejs.org/"
            exit 1
            ;;
    esac
    echo "[提示] Node.js 安装完成"
fi

echo "[1/3] 构建前端..."
cd frontend
npm ci --prefer-offline --engine-strict
npm run build

echo "[2/3] 构建后端..."
cd ../backend
go build -mod=readonly -o vte .

# 启动
echo "[3/3] 启动服务..."
echo
echo "========================================"
echo "  VTE 已启动"
echo "  访问地址: http://127.0.0.1:8050"
echo "  管理员: admin；初始密码见启动日志或 ADMIN_PASSWORD"
echo "  按 Ctrl+C 停止服务"
echo "========================================"
echo

exec ./vte
