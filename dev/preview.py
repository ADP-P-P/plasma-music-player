#!/usr/bin/env python3
"""本地预览器：PySide6 加载任意 QML，按真实尺寸抓图。用法: preview.py <qml> <out.png> [delay_ms]"""
import sys
from pathlib import Path

from PySide6.QtCore import QTimer, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView

qml = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else Path(__file__).resolve().parent / "gallery/contents/ui/main.qml"
out = sys.argv[2] if len(sys.argv) > 2 else "/tmp/gallery.png"
delay = int(sys.argv[3]) if len(sys.argv) > 3 else 1800

app = QGuiApplication(sys.argv)
view = QQuickView()
view.setResizeMode(QQuickView.SizeViewToRootObject)
view.setSource(QUrl.fromLocalFile(str(qml)))
if view.status() == QQuickView.Error:
    for err in view.errors():
        print("QML ERROR:", err.toString(), file=sys.stderr)
    sys.exit(1)
view.setTitle("musiccard-preview")
view.show()


def grab():
    img = view.grabWindow()
    if img.isNull():
        print("GRAB FAILED", file=sys.stderr)
        app.exit(2)
        return
    img.save(out)
    print("SAVED", out, img.width(), "x", img.height())
    app.quit()


def prepare():
    root = view.rootObject()
    if root is not None:
        view.resize(int(root.width()), int(root.height()))
    QTimer.singleShot(delay, grab)

QTimer.singleShot(250, prepare)
app.exec()
