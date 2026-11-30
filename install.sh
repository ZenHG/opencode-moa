#!/bin/bash
# install.sh — MoA 安装脚本（增量合并 opencode.json）
# 用法: bash ./install.sh
# 兼容: Linux / macOS / Windows (Git Bash / WSL / MSYS2)
# 需要: 先将 .opencode/ 复制到当前目录

set -e

# --install-jq: jq 缺失时自动用系统包管理器安装（apt-get/brew/dnf），先检查再安装
INSTALL_JQ=0
for arg in "$@"; do
    case "$arg" in
        --install-jq) INSTALL_JQ=1 ;;
        *) ;;
    esac
done

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
GRAY='\033[0;37m'
NC='\033[0m'

ok() { echo -e "  ${GREEN}✓ $1${NC}"; }
skip() { echo -e "  ${GRAY}- $1${NC}"; }
fail() { echo -e "  ${RED}✗ $1${NC}"; }

# 0. 运行环境检查（缺失给指引，不阻断合并——配置可先行，运行时后装）
echo "--- 环境检查 ---"
if ! command -v pwsh >/dev/null 2>&1; then
  echo -e "  ${YELLOW}⚠ 未找到 pwsh（PowerShell 7+）—— run-all 验证 / bootstrap 自举 / long-loop 循环均需 pwsh。${NC}"
  case "$(uname -s)" in
    Darwin)
      echo -e "  ${CYAN}  安装: brew install --cask powershell${NC}" ;;
    MINGW*|MSYS*|CYGWIN*)
      echo -e "  ${CYAN}  安装（Windows 必须官方 MSI）: winget install Microsoft.PowerShell${NC}"
      echo -e "  ${CYAN}  或自动 MSI: powershell -File install.ps1 -InstallPwsh（勿用 zip 解压版）${NC}" ;;
    *)
      echo -e "  ${CYAN}  安装: 见 https://learn.microsoft.com/powershell${NC}" ;;
  esac
fi
if ! command -v opencode >/dev/null 2>&1; then
  echo -e "  ${YELLOW}⚠ 未找到 opencode CLI —— MoA 流水线与 LongLoop 都依赖它驱动每轮会话。${NC}"
  echo -e "  ${CYAN}  安装 V2: curl -fsSL https://opencode.ai/v2/install | bash（Windows 用 Git Bash；官方不支持 Windows 包管理器）${NC}"
  echo -e "  ${GRAY}  装好后若仍找不到，设置环境变量 OPENCODE_BIN 指向 opencode 可执行文件。${NC}"
fi

gen_placeholder() {
    if jq -e '.providers["opencode-go"].settings.apiKey' "$OPENCODE_JSON" >/dev/null 2>&1; then
        skip "opencode-go 凭据已存在，未覆盖"
        return
    fi
    echo "  ⚠ 未提供 key。写入占位符 <YOUR_GO_API_KEY> 到 opencode.json。"
    jq --arg key "<YOUR_GO_API_KEY>" '
        .providers["opencode-go"].settings = { "baseURL": "https://opencode.ai/zen/go/v1", "apiKey": $key }' "$OPENCODE_JSON" > "${OPENCODE_JSON}.tmp" && mv "${OPENCODE_JSON}.tmp" "$OPENCODE_JSON"
    ok "opencode-go 凭据已写入（占位符 key），请替换 <YOUR_GO_API_KEY>"
    echo "  编辑 opencode.json 的 providers.opencode-go.settings.apiKey 填入真实 key，再重启 OpenCode。"
}

echo ""
echo -e "${CYAN}=== OpenCode MoA 安装 ===${NC}"

PROJECT_DIR=$(pwd)
OPENCODE_JSON="$PROJECT_DIR/opencode.json"
MOA_DIR="$PROJECT_DIR/.opencode"

# 1. 检查 .opencode 目录
echo ""
echo -e "${YELLOW}[1/3] 检查 .opencode/ 目录...${NC}"
if [ -d "$MOA_DIR" ]; then
    AGENT_COUNT=$(ls "$MOA_DIR/agents/"*.md 2>/dev/null | wc -l | tr -d ' ')
    ok ".opencode/ 存在 ($AGENT_COUNT agents)"
else
    fail ".opencode/ 不存在"
    echo "  请先克隆仓库并复制 .opencode/ 到当前目录"
    echo "  git clone https://github.com/ZenHG/opencode-moa.git tmp"
    echo "  cp -r tmp/.opencode/ ."
    exit 1
fi

# 2. 合并 opencode.json
echo ""
echo -e "${YELLOW}[2/3] 合并 opencode.json...${NC}"

MOA_JSON='{
  "$schema": "https://opencode.ai/config.json",
  "default_agent": "门童",
  "experimental": {
    "todo": true,
    "subagent_depth": 2
  },
  "permissions": [
    { "action": "*", "resource": "*", "effect": "ask" },
    { "action": "shell", "resource": "*", "effect": "ask" },
    { "action": "moa-loop_*", "resource": "*", "effect": "allow" },
    { "action": "grep", "resource": "*", "effect": "allow" },
    { "action": "glob", "resource": "*", "effect": "allow" },
    { "action": "list", "resource": "*", "effect": "allow" },
    { "action": "shell", "resource": "git status *", "effect": "allow" },
    { "action": "shell", "resource": "git diff *", "effect": "allow" },
    { "action": "shell", "resource": "git log *", "effect": "allow" },
    { "action": "shell", "resource": "grep *", "effect": "allow" },
    { "action": "shell", "resource": "rg *", "effect": "allow" },
    { "action": "shell", "resource": "Select-String *", "effect": "allow" },
    { "action": "shell", "resource": "ls *", "effect": "allow" },
    { "action": "shell", "resource": "Get-ChildItem *", "effect": "allow" },
    { "action": "shell", "resource": "Get-Content *", "effect": "allow" },
    { "action": "shell", "resource": "cd *", "effect": "allow" },
    { "action": "shell", "resource": "npm run *", "effect": "allow" },
    { "action": "shell", "resource": "pwsh .opencode/tests/*", "effect": "allow" },
    { "action": "shell", "resource": "*$env:TEMP*", "effect": "allow" },
    { "action": "shell", "resource": "*$env:TMP*", "effect": "allow" },
    { "action": "shell", "resource": "*/tmp/*", "effect": "allow" },
    { "action": "shell", "resource": "rm *", "effect": "ask" },
    { "action": "shell", "resource": "del *", "effect": "ask" },
    { "action": "shell", "resource": "Remove-Item *", "effect": "ask" },
    { "action": "shell", "resource": "rd *", "effect": "ask" },
    { "action": "shell", "resource": "rmdir *", "effect": "ask" },
    { "action": "subagent", "resource": "*", "effect": "deny" },
    { "action": "subagent", "resource": "工具人", "effect": "allow" },
    { "action": "subagent", "resource": "工具人-mimo", "effect": "allow" },
    { "action": "subagent", "resource": "闪电侠", "effect": "allow" },
    { "action": "subagent", "resource": "视觉翻译", "effect": "allow" },
    { "action": "subagent", "resource": "中级·工程", "effect": "allow" },
    { "action": "subagent", "resource": "中级·创意", "effect": "allow" },
    { "action": "subagent", "resource": "中级·码农", "effect": "allow" },
    { "action": "subagent", "resource": "中级·融合", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·架构", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·规划", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·工程", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·融合", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·执行", "effect": "allow" },
    { "action": "subagent", "resource": "旗舰·质检", "effect": "allow" },
    { "action": "subagent", "resource": "前端·还原", "effect": "allow" },
    { "action": "subagent", "resource": "前端·逻辑", "effect": "allow" },
    { "action": "subagent", "resource": "前端·动效", "effect": "allow" },
    { "action": "subagent", "resource": "前端·总工", "effect": "allow" },
    { "action": "subagent", "resource": "融合·保底", "effect": "allow" },
    { "action": "subagent", "resource": "残差提取", "effect": "allow" },
    { "action": "subagent", "resource": "置信度评估", "effect": "allow" },
    { "action": "webfetch", "resource": "*", "effect": "allow" },
    { "action": "read", "resource": "*", "effect": "allow" },
    { "action": "read", "resource": "*.env", "effect": "deny" },
    { "action": "read", "resource": "*.env.*", "effect": "deny" },
    { "action": "read", "resource": "*.env.example", "effect": "allow" },
    { "action": "external_directory", "resource": "*", "effect": "ask" }
  ],
  "agents": {
    "中级·工程": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "中级·创意": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "中级·码农": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "中级·融合": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "旗舰·架构": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "旗舰·规划": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "旗舰·工程": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "旗舰·融合": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "旗舰·执行": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "moa-loop_*", "resource": "*", "effect": "allow" }
      ]
    },
    "旗舰·质检": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "前端·逻辑": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "前端·动效": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "前端·总工": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "融合·保底": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "残差提取": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    },
    "置信度评估": {
      "permissions": [
        { "action": "*_*", "resource": "*", "effect": "deny" },
        { "action": "read", "resource": "*", "effect": "deny" },
        { "action": "shell", "resource": "*", "effect": "deny" },
        { "action": "grep", "resource": "*", "effect": "deny" },
        { "action": "glob", "resource": "*", "effect": "deny" },
        { "action": "list", "resource": "*", "effect": "deny" },
        { "action": "webfetch", "resource": "*", "effect": "deny" },
        { "action": "websearch", "resource": "*", "effect": "deny" },
        { "action": "edit", "resource": "*", "effect": "deny" }
      ]
    }
  },
  "compaction": {
    "auto": true,
    "buffer": 15000
  },
  "mcp": {
    "servers": {
      "moa-loop": {
        "type": "local",
        "command": ["node", "longloop/server.js"],
        "disabled": false,
        "protocol": "legacy"
      }
    }
  },
  "share": "manual",
  "snapshots": true,
  "providers": {
    "opencode-go": {
      "models": {
        "deepseek-v4.1-flash": {
          "name": "DeepSeek V4.1 Flash 1017",
          "limit": { "context": 1000000, "output": 384000 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.1-high", "settings": { "temperature": 0.1, "reasoningEffort": "high" } },
            { "id": "t0.2-high", "settings": { "temperature": 0.2, "reasoningEffort": "high" } },
            { "id": "t0.2-max", "settings": { "temperature": 0.2, "reasoningEffort": "max" } },
            { "id": "t0.3-high", "settings": { "temperature": 0.3, "reasoningEffort": "high" } },
            { "id": "t0.3-max", "settings": { "temperature": 0.3, "reasoningEffort": "max" } },
            { "id": "t0.4-max", "settings": { "temperature": 0.4, "reasoningEffort": "max" } },
            { "id": "t0.5-max", "settings": { "temperature": 0.5, "reasoningEffort": "max" } }
          ]
        },
        "deepseek-v4-pro": {
          "name": "DeepSeek V4 Pro",
          "limit": { "context": 1000000, "output": 384000 },
          "capabilities": { "tools": true, "input": ["text"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.2-max", "settings": { "temperature": 0.2, "reasoningEffort": "max" } },
            { "id": "t0.3-max", "settings": { "temperature": 0.3, "reasoningEffort": "max" } }
          ]
        },
        "kimi-k2.7-code": {
          "name": "Kimi K2.7 Code",
          "limit": { "context": 262144, "output": 262144 },
          "capabilities": { "tools": false, "input": ["text", "image"], "output": ["text"], "temperature": false },
          "variants": [
            { "id": "default", "settings": {} }
          ]
        },
        "kimi-k3.1-pro": {
          "name": "Kimi K3.1 Pro",
          "limit": { "context": 1048576, "output": 1048576 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": false },
          "variants": [
            { "id": "high", "settings": { "reasoningEffort": "high" } }
          ]
        },
        "mimo-v2.6-flash": {
          "name": "MiMo-V2.6-Flash",
          "limit": { "context": 1048576, "output": 131072 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.1", "settings": { "temperature": 0.1 } }
          ]
        },
        "mimo-v2.6-pro": {
          "name": "MiMo-V2.6-Pro",
          "limit": { "context": 1048576, "output": 131072 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.5", "settings": { "temperature": 0.5 } }
          ]
        },
        "qwen3.7-plus": {
          "name": "Qwen3.7 Plus",
          "limit": { "context": 1000000, "output": 65536 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.2", "settings": { "temperature": 0.2 } },
            { "id": "t0.3", "settings": { "temperature": 0.3 } },
            { "id": "t0.4", "settings": { "temperature": 0.4 } },
            { "id": "t0.5", "settings": { "temperature": 0.5 } }
          ]
        },
        "qwen3.8-max": {
          "name": "Qwen3.8 Max",
          "limit": { "context": 1000000, "output": 131072 },
          "capabilities": { "tools": true, "input": ["text", "image"], "output": ["text"], "temperature": true },
          "variants": [
            { "id": "t0.4-xhigh", "settings": { "temperature": 0.4, "reasoningEffort": "xhigh" } }
          ]
        }
      }
    }
  }
}'

# 合并 MoA 配置 + 用户配置 + 平台删除禁令（jq 就绪后调用）
merge_config() {
    # Windows 保留 del/rd/rmdir/Remove-Item 禁令；Unix 部署移除（平台纯净）
    if uname -s | grep -qiE 'mingw|msys|cygwin'; then
        DROP='[]'
    else
        DROP='["del *","Remove-Item *","rd *","rmdir *"]'
    fi
    USER_PROVIDERS=$(jq '.providers // empty' "$OPENCODE_JSON" 2>/dev/null || echo "")
    USER_MODEL=$(jq '.model // empty' "$OPENCODE_JSON" 2>/dev/null || echo "")
    echo "$MOA_JSON" | jq \
        --argjson drop "$DROP" \
        --argjson providers "${USER_PROVIDERS:-null}" \
        --argjson model "${USER_MODEL:-null}" \
        '.permissions |= map(select(.resource as $r | ($drop | index($r)) == null)) |
         . + (if $providers != null then {providers: $providers} else {} end) +
         (if $model != null then {model: $model} else {} end)' \
        > "$OPENCODE_JSON"
    ok "配置已合并（保留用户 providers/model）"
}

if [ -f "$OPENCODE_JSON" ]; then
    skip "已有 opencode.json，备份原文件"
    BACKUP="$OPENCODE_JSON.bak.$(date +%Y%m%d-%H%M%S)"
    cp "$OPENCODE_JSON" "$BACKUP"
    ok "已备份到 $(basename "$BACKUP")"
    
    if command -v jq &> /dev/null; then
        merge_config
    else
        if [ "$INSTALL_JQ" = "1" ]; then
            echo -e "  ${YELLOW}jq 未安装，自动安装...${NC}"
            if command -v apt-get &> /dev/null; then
                (sudo apt-get install -y jq 2>/dev/null || apt-get install -y jq 2>/dev/null) || true
            elif command -v brew &> /dev/null; then
                brew install jq 2>/dev/null || true
            elif command -v dnf &> /dev/null; then
                (sudo dnf install -y jq 2>/dev/null || dnf install -y jq 2>/dev/null) || true
            else
                fail "未找到支持的包管理器（apt-get/brew/dnf），请手动安装 jq"
                exit 1
            fi
        fi
        if command -v jq &> /dev/null; then
            merge_config
        else
            fail "未安装 jq，无法自动合并"
            echo "  请手动合并 opencode.json，或安装 jq："
            echo "  apt install jq / brew install jq / choco install jq"
            echo "  或加 --install-jq 自动安装"
            echo "  参考: https://github.com/ZenHG/opencode-moa#方式三手动安装"
            exit 1
        fi
    fi
else
    skip "opencode.json 不存在，请先配置 OpenCode"
    echo "  请先在 opencode.json 中配置 Go provider，然后重新运行此脚本"
    exit 1
fi

# 2.5 检查 opencode-go provider，交互环境提示输入 key
HAS_GO=$(jq '.provider["opencode-go"] // empty' "$OPENCODE_JSON" 2>/dev/null)
if [ -z "$HAS_GO" ]; then
    echo ""
    echo -e "${YELLOW}⚠️ 未检测到 opencode-go provider。22 个 agent 全部使用 opencode-go/<model>，需要 Go API Key。${NC}"
    if [ -t 0 ]; then
        echo "  可以在 opencode.ai/auth 创建后输入（直接回车跳过）："
        printf "  Go API Key: "
        read API_KEY
        if [ -n "$API_KEY" ]; then
            jq --arg key "$API_KEY" '.provider["opencode-go"] = {
                "npm": "@ai-sdk/openai-compatible",
                "name": "OpenCode Go (MoA)",
                "options": {
                    "baseURL": "https://opencode.ai/zen/go/v1",
                    "apiKey": $key
                },
                "models": {
                    "deepseek-v4-flash": {"name": "deepseek-v4-flash"},
                    "mimo-v2.5": {"name": "mimo-v2.5"},
                    "mimo-v2.5-pro": {"name": "mimo-v2.5-pro"},
                    "minimax-m3": {"name": "minimax-m3"},
                    "glm-5.2": {"name": "glm-5.2"},
                    "qwen3.7-max": {"name": "qwen3.7-max"},
                    "qwen3.7-plus": {"name": "qwen3.7-plus"},
                    "kimi-k2.7-code": {"name": "kimi-k2.7-code"},
                    "deepseek-v4-pro": {"name": "deepseek-v4-pro"},
                    "kimi-k2.6": {"name": "kimi-k2.6"},
                    "kimi-k3": {"name": "kimi-k3"}
                }
            } | .model = "opencode-go/deepseek-v4-flash"' "$OPENCODE_JSON" > "${OPENCODE_JSON}.tmp" && mv "${OPENCODE_JSON}.tmp" "$OPENCODE_JSON"
            ok "opencode-go provider 已配置"
        else
            echo "  ⚠ 跳过交互输入，生成占位符文件。" 
            gen_placeholder
        fi
    else
        echo "  ⚠ 非交互环境，生成占位符文件。"
        gen_placeholder
    fi
fi

# 3. 验证
echo ""
echo -e "${YELLOW}[3/3] 验证部署...${NC}"

AGENT_COUNT=$(ls "$MOA_DIR/agents/"*.md 2>/dev/null | wc -l | tr -d ' ')
CMD_COUNT=$(ls "$MOA_DIR/commands/"*.md 2>/dev/null | wc -l | tr -d ' ')
SKILL_COUNT=$(find "$MOA_DIR/skills" -name "SKILL.md" 2>/dev/null | wc -l | tr -d ' ')

[ "$AGENT_COUNT" -gt 0 ] && ok "Agents: $AGENT_COUNT" || fail "Agents: $AGENT_COUNT"
[ "$CMD_COUNT" -gt 0 ] && ok "Commands: $CMD_COUNT" || fail "Commands: $CMD_COUNT"
[ "$SKILL_COUNT" -gt 0 ] && ok "Skills: $SKILL_COUNT" || fail "Skills: $SKILL_COUNT"
ok "Config: ok"
if [ -f "$PROJECT_DIR/longloop/server.js" ]; then
    ok "LongLoop MCP: ok"
else
    echo -e "  ${YELLOW}⚠ longloop/ 未复制 —— moa-loop MCP（长程自完善状态工具）将不可用${NC}"
    echo -e "  ${GRAY}-> 从仓库复制: cp -r <opencode-moa 路径>/longloop/ .${NC}"
fi
if command -v node &> /dev/null; then
    NODE_VER=$(node --version 2>/dev/null)
    NODE_MAJOR=$(echo "$NODE_VER" | sed -E 's/v([0-9]+).*/\1/')
    if [ -n "$NODE_MAJOR" ] && [ "$NODE_MAJOR" -ge 14 ] 2>/dev/null; then
        ok "Node.js: ok ($NODE_VER)"
    else
        echo -e "  ${YELLOW}⚠ node $NODE_VER < 14 —— moa-loop MCP 需要 >= 14${NC}"
    fi
else
    echo -e "  ${YELLOW}⚠ node 未安装 —— moa-loop MCP（长程自完善状态工具）不可用${NC}"
    echo -e "  ${GRAY}-> 安装: https://nodejs.org （LTS 版）${NC}"
fi

echo ""
echo -e "${CYAN}=== 安装完成 ===${NC}"
echo -e "${YELLOW}重启 OpenCode 使配置生效。${NC}"
echo -e "${YELLOW}按 Tab 循环切换 agent（Win 桌面端亦可用 Ctrl+.）切换到「门童」开始使用。${NC}"
