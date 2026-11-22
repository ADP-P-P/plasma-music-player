#!/usr/bin/env python3
"""本地预览器：用 PySide6 直接加载 dev/gallery 的 QML，按真实尺寸截图，不安装部件。"""
import sys
from pathlib import Path

from PySide6.QtCore import QUrl, QTimer
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView

ROOT = Path(__file__).resolve().parent.parent
qml = ROOT / "dev" / "gallery" / "contents" / "ui" / "main.qml"

app = QGuiApplication(sys.argv)
view = QQuickView()
view.setResizeMode(QQuickView.SizeRootObjectToView)
view.setSource(QUrl.fromLocalFile(str(qml)))
if view.status() == QQuickView.Error:
    for err in view.errors():
        print("QML ERROR:", err.toString(), file=sys.stderr)
    sys.exit(1)
view.setTitle("musiccard-preview")
view.show()

# 2.5 秒后自动退出，方便脚本截图
QTimer.singleShot(int(sys.argv[1]) if len(sys.argv) > 1 else 6000, app.quit)
app.exec()
