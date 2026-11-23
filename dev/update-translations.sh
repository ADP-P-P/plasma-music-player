#!/usr/bin/env bash
# 从 QML 重新抽取字符串，合并进已有翻译，再重新编译 .mo
set -euo pipefail
cd "$(dirname "$0")/.."

DOMAIN="plasma_applet_org.meteorimpact.musiccard"
POT="po/$DOMAIN.pot"

python3 dev/extract-strings.py > "$POT"

if command -v msgmerge >/dev/null 2>&1; then
    shopt -s nullglob
    for po in po/*.po; do
        msgmerge --quiet --update --backup=none "$po" "$POT"
    done
else
    echo "没有 msgmerge，跳过与已有 .po 的合并。" >&2
fi

./dev/build-locale.sh
