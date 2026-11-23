#!/usr/bin/env bash
# 安装 / 更新 Music Card 到用户部件目录
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "找不到 kpackagetool6，请先安装 Plasma 6 的 kpackage 工具。" >&2
    exit 1
fi

PLUGIN_ID="org.meteorimpact.musiccard"
SRC="package/org.meteorimpact.musiccard"
DEST="$HOME/.local/share/plasma/plasmoids"

mkdir -p "$DEST"
if [ -e "$DEST/$PLUGIN_ID" ]; then
    echo "已安装过，执行升级…"
    kpackagetool6 --type Plasma/Applet --upgrade "$SRC"
else
    echo "安装…"
    kpackagetool6 --type Plasma/Applet --install "$SRC"
fi
echo "完成。桌面右键 → 添加部件 → 搜索「音乐卡片」。"
