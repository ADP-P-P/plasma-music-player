#!/usr/bin/env python3
"""本地预览器：PySide6 加载任意 QML，按真实尺寸抓图。

用法: preview.py <qml> <out.png> [delay_ms]

preview.py 不在 plasmashell 里跑，没有 KLocalizedContext 提供的 i18n()，
所以这里按系统语言加载部件包里的 .mo，并用一个 QObject 包成 i18n 函数注入
QML 上下文；找不到对应语言的翻译时回退到英文源码。
"""
import gettext
import sys
from pathlib import Path

from PySide6.QtCore import QObject, QTimer, QUrl, Slot
from PySide6.QtGui import QGuiApplication
from PySide6.QtQuick import QQuickView

HERE = Path(__file__).resolve().parent
LOCALE_DIR = HERE.parent / "package/org.meteorimpact.musiccard/contents/locale"
DOMAIN = "plasma_applet_org.meteorimpact.musiccard"


class Catalog(QObject):
    def __init__(self, catalog):
        super().__init__()
        self._catalog = catalog

    @Slot(str, result=str)
    def translate(self, text):
        return self._catalog.gettext(text)


def load_catalog():
    try:
        return gettext.translation(DOMAIN, localedir=str(LOCALE_DIR), fallback=True)
    except OSError:
        return gettext.NullTranslations()


def install_translator(view):
    catalog = Catalog(load_catalog())
    engine = view.engine()
    # 放进 JS 全局对象：上下文属性在 evaluate 出来的函数闭包里看不到
    engine.globalObject().setProperty("_catalog", engine.newQObject(catalog))
    translate = engine.evaluate("(function(text) { return _catalog.translate(text); })")
    view.rootContext().setContextProperty("i18n", translate)
    # QML 里常见的 i18n 变体；预览器只需要拿到消息文本，上下文/域名参数忽略
    view.rootContext().setContextProperty(
        "i18nc", engine.evaluate("(function(context, text) { return _catalog.translate(text); })")
    )
    view.rootContext().setContextProperty(
        "i18nd", engine.evaluate("(function(domain, text) { return _catalog.translate(text); })")
    )
    view.rootContext().setContextProperty(
        "i18ndc", engine.evaluate("(function(domain, context, text) { return _catalog.translate(text); })")
    )
    view.rootContext().setContextProperty(
        "xi18n", engine.evaluate("(function(text) { return _catalog.translate(text); })")
    )
    view.rootContext().setContextProperty(
        "xi18nc", engine.evaluate("(function(context, text) { return _catalog.translate(text); })")
    )
    return catalog


def main():
    qml = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE / "gallery/contents/ui/main.qml"
    out = sys.argv[2] if len(sys.argv) > 2 else "/tmp/gallery.png"
    delay = int(sys.argv[3]) if len(sys.argv) > 3 else 1800

    app = QGuiApplication(sys.argv)
    view = QQuickView()
    _catalog = install_translator(view)  # 保持 QObject 存活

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


if __name__ == "__main__":
    main()
