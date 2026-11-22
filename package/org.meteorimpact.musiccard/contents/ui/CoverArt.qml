import QtQuick

import "ColorUtils.js" as ColorUtils

// 从封面里抽一个主色：把封面画到 36x36 的 Canvas 上再按饱和度加权采样。
Item {
    id: sampler
    property url source
    property color dominantColor: "transparent"
    property bool valid: false

    width: 0
    height: 0
    visible: false

    Image {
        id: sampleImage
        width: 48
        height: 48
        source: sampler.source
        sourceSize: Qt.size(48, 48)
        fillMode: Image.PreserveAspectCrop
        visible: false
        asynchronous: true
        cache: true
        onStatusChanged: {
            sampler.valid = false;
            if (status === Image.Ready) {
                canvas.requestPaint();
            }
        }
    }

    Canvas {
        id: canvas
        width: 36
        height: 36
        visible: false
        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (sampleImage.status !== Image.Ready) {
                return;
            }
            try {
                ctx.drawImage(sampleImage, 0, 0, width, height);
                const pixels = ctx.getImageData(0, 0, width, height).data;
                const c = ColorUtils.dominantFromPixels(pixels);
                sampler.dominantColor = ColorUtils.fromUnit(c.r, c.g, c.b);
                sampler.valid = true;
            } catch (e) {
                sampler.valid = false;
            }
        }
    }

    onSourceChanged: {
        valid = false;
        if (sampleImage.status === Image.Ready) {
            canvas.requestPaint();
        }
    }
}
