#!/usr/bin/env bash
# 校验 QML 里的 i18n 字符串是否都已进入 .po，并拒绝未翻译/模糊条目。
# 用法：./dev/check-translations.sh
set -euo pipefail
cd "$(dirname "$0")/.."

for tool in msgattrib msgcmp; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "需要 gettext 的 $tool，请先安装 gettext。" >&2
        exit 1
    fi
done

TMP_POT="$(mktemp)"
trap 'rm -f "$TMP_POT"' EXIT

python3 dev/extract-strings.py > "$TMP_POT"

shopt -s nullglob
po_files=(po/*.po)
if [ ${#po_files[@]} -eq 0 ]; then
    echo "po/ 下没有 .po 文件。" >&2
    exit 1
fi

status=0
for po in "${po_files[@]}"; do
    # .po 必须覆盖模板里的所有 msgid（含 fuzzy/未翻译条目，下面再单独统计）
    if ! msgcmp --use-fuzzy --use-untranslated "$po" "$TMP_POT" >/dev/null 2>&1; then
        echo "缺少模板中的条目：$po" >&2
        msgcmp --use-fuzzy --use-untranslated "$po" "$TMP_POT" >&2 || true
        status=1
    fi

    # msgattrib 有内容时会先输出文件头（msgid ""），统计时跳过第一行
    untranslated="$(msgattrib --untranslated --no-obsolete "$po" | grep '^msgid ' | tail -n +2 | wc -l | tr -d ' ' || true)"
    if [ "$untranslated" -gt 0 ]; then
        echo "$po 有 $untranslated 条未翻译：" >&2
        msgattrib --untranslated --no-obsolete "$po" | grep '^msgid ' | tail -n +2 | sed 's/^/  /' >&2
        status=1
    fi

    fuzzy="$(msgattrib --only-fuzzy --no-obsolete "$po" | grep '^msgid ' | tail -n +2 | wc -l | tr -d ' ' || true)"
    if [ "$fuzzy" -gt 0 ]; then
        echo "$po 有 $fuzzy 条模糊翻译：" >&2
        msgattrib --only-fuzzy --no-obsolete "$po" | grep '^msgid ' | tail -n +2 | sed 's/^/  /' >&2
        status=1
    fi
done

if [ "$status" -ne 0 ]; then
    echo "翻译检查失败：请补全 msgstr 并消除模糊条目后重试。" >&2
    exit 1
fi

echo "翻译检查通过（${#po_files[@]} 个语言）。"