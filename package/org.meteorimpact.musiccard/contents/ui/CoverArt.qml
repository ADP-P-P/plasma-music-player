import QtQuick

import "ColorUtils.js" as ColorUtils

// 从封面里抽主色。
// Qt 6 的 Canvas 不能直接 drawImage(QML Image item)（画进去是空的），
// 所以这里用 drawImage(url) 让 Canvas 自己异步加载图片，加载完触发 onImageLoaded 再重画。
Item {
    id: sampler
    property url source
    property color dominantColor: "transparent"
    property bool valid: false

    width: 0
    height: 0
    visible: false

    Canvas {
        id: canvas
        width: 36
        height: 36
        opacity: 0
        onImageLoaded: requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (!sampler.source) {
                return;
            }
            const url = String(sampler.source);
            if (url.length === 0) {
                return;
            }
            ctx.drawImage(url, 0, 0, width, height);
            try {
                const pixels = ctx.getImageData(0, 0, width, height).data;
                const c = ColorUtils.dominantFromPixels(pixels);
                if (!c) {
                    sampler.valid = false;
                    return;
                }
                sampler.dominantColor = ColorUtils.fromUnit(c.r, c.g, c.b);
                sampler.valid = true;
            } catch (e) {
                sampler.valid = false;
            }
        }
    }

    onSourceChanged: {
        valid = false;
        canvas.requestPaint();
    }
    Component.onCompleted: canvas.requestPaint()
}
