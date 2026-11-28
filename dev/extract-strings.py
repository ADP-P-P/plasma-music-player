#!/usr/bin/env python3
"""Extract translatable strings from the applet's QML and write a gettext template.

Supports the i18n forms that can appear in Plasma QML:
i18n("text"), i18nc("context", "text"), i18nd("domain", "text"),
i18ndc("domain", "context", "text"), xi18n("text") and xi18nc("context", "text").
The message text is the last string literal before any runtime arguments.

Usage:
    python3 dev/extract-strings.py > po/plasma_applet_org.meteorimpact.musiccard.pot
"""
from __future__ import annotations

import ast
import datetime as dt
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "package" / "org.meteorimpact.musiccard" / "contents"
# 匹配 i18n 家族里带一个消息文本的调用；上下文/域名参数只用于查找，不进 POT。
# 末尾允许跟运行参数，例如 i18n("Track: %1", track)。
PATTERN = re.compile(
    r'\b(?:i18ndc|i18nd|i18nc|xi18nc|xi18n|i18n)\s*\('
    r'\s*(?:"(?:[^"\\]|\\.)*"\s*,\s*)*'
    r'"(?P<text>(?:[^"\\]|\\.)*)"'
    r'\s*(?:,[^)]*)?\)'
)

entries: dict[str, list[str]] = {}

for path in sorted(SRC.rglob("*.qml")):
    rel = path.relative_to(ROOT).as_posix()
    for lineno, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        comment = line.find("//")
        for match in PATTERN.finditer(line):
            if 0 <= comment < match.start():
                continue
            text = ast.literal_eval('"' + match.group("text") + '"')
            entries.setdefault(text, []).append(f"{rel}:{lineno}")


def po_escape(text: str) -> str:
    return text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


stamp = dt.datetime.now().astimezone().strftime("%Y-%m-%d %H:%M%z")
print(rf'''# Translation template for Music Card.
# Copyright (C) 2026 meteorimpact
# Distributed under the MIT license, see LICENSE.
#
msgid ""
msgstr ""
"Project-Id-Version: plasma-music-player 1.0.0\n"
"Report-Msgid-Bugs-To: \n"
"POT-Creation-Date: {stamp}\n"
"PO-Revision-Date: YEAR-MO-DA HO:MI+ZONE\n"
"Last-Translator: FULL NAME <EMAIL@ADDRESS>\n"
"Language-Team: LANGUAGE <LL@li.org>\n"
"Language: \n"
"MIME-Version: 1.0\n"
"Content-Type: text/plain; charset=UTF-8\n"
"Content-Transfer-Encoding: 8bit\n"''')

for text, refs in entries.items():
    print()
    for ref in refs:
        print(f"#: {ref}")
    print(f'msgid "{po_escape(text)}"')
    print('msgstr ""')
