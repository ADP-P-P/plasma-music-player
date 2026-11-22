#!/usr/bin/env bash
# 卸载 Music Card（不动你的桌面布局）
set -euo pipefail
kpackagetool6 --type Plasma/Applet --remove org.meteorimpact.musiccard
echo "已卸载。"
