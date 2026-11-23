#!/usr/bin/env bash
# 卸载 Music Card（不动你的桌面布局）
set -euo pipefail

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "找不到 kpackagetool6，请先安装 Plasma 6 的 kpackage 工具。" >&2
    exit 1
fi

kpackagetool6 --type Plasma/Applet --remove org.meteorimpact.musiccard
echo "已卸载。"
