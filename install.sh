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

# 先按 po/ 重新编译翻译，避免包里的 .mo 和源码/译文不同步，
# 导致设置页新增文案在运行中的对话框里回退成英文。
if [ -x dev/build-locale.sh ]; then
    if command -v msgfmt >/dev/null 2>&1; then
        ./dev/build-locale.sh
    else
        echo "提示：未找到 gettext 的 msgfmt，跳过重新编译翻译，使用包内已有 .mo。" >&2
    fi
fi

# 安装前提醒缺失/模糊的译文；不阻塞安装，缺失文案会回退英文
if [ -x dev/check-translations.sh ] && command -v msgattrib >/dev/null 2>&1; then
    ./dev/check-translations.sh || echo "警告：翻译未完全同步，继续安装；缺失文案会回退英文。" >&2
fi

mkdir -p "$DEST"
if [ -e "$DEST/$PLUGIN_ID" ]; then
    echo "已安装过，执行升级…"
    kpackagetool6 --type Plasma/Applet --upgrade "$SRC"
else
    echo "安装…"
    kpackagetool6 --type Plasma/Applet --install "$SRC"
fi
echo "完成。桌面右键 → 添加部件 → 搜索「音乐卡片」。"
echo "如果部件已经在运行，请重启 plasmashell 让新 QML 和翻译生效："
echo "  systemctl --user restart plasma-plasmashell.service"
