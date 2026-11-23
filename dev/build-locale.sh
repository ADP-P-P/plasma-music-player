#!/usr/bin/env bash
# 把 po/*.po 编译成部件包里的 gettext 目录（contents/locale/<lang>/LC_MESSAGES/）
set -euo pipefail
cd "$(dirname "$0")/.."

DOMAIN="plasma_applet_org.meteorimpact.musiccard"
LOCALE_ROOT="package/org.meteorimpact.musiccard/contents/locale"

if ! command -v msgfmt >/dev/null 2>&1; then
    echo "需要 gettext 的 msgfmt，请先安装 gettext。" >&2
    exit 1
fi

shopt -s nullglob
po_files=(po/*.po)
if [ ${#po_files[@]} -eq 0 ]; then
    echo "po/ 下没有 .po 文件。" >&2
    exit 1
fi

for po in "${po_files[@]}"; do
    lang="$(basename "$po" .po)"
    out_dir="$LOCALE_ROOT/$lang/LC_MESSAGES"
    mkdir -p "$out_dir"
    echo "编译 $po -> $out_dir/$DOMAIN.mo"
    msgfmt --check -o "$out_dir/$DOMAIN.mo" "$po"
done
