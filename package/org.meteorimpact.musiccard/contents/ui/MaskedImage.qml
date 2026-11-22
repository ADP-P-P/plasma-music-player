import QtQuick
import QtQuick.Effects

// 圆角图片 + 可选模糊（MultiEffect 做 blur + mask，封面、背景都用它）
Item {
    id: root
    property url source
    property int radius: 12
    property bool blurred: false
    property real blurAmount: 0.85
    property real brightness: 0.0
    property real saturation: 1.0
    property int decodeSize: 0
    property bool coverFill: true
    // "all" = 四角全圆；"left" = 只圆左边两角（做切块封面用）
    property string maskMode: "all"

    readonly property bool ready: image.status === Image.Ready

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        fillMode: root.coverFill ? Image.PreserveAspectCrop : Image.PreserveAspectFit
        visible: false
        asynchronous: true
        cache: true
        sourceSize: root.decodeSize > 0
            ? Qt.size(root.decodeSize, root.decodeSize)
            : Qt.size(Math.max(64, Math.ceil(root.width * 2)), Math.max(64, Math.ceil(root.height * 2)))
    }

    Item {
        id: mask
        anchors.fill: parent
        visible: false
        layer.enabled: true

        Rectangle {
            x: 0
            y: 0
            width: root.maskMode === "left" ? Math.ceil(mask.width / 2) + root.radius : mask.width
            height: mask.height
            radius: root.radius
            color: "white"
        }
        Rectangle {
            visible: root.maskMode === "left"
            x: Math.ceil(mask.width / 2)
            y: 0
            width: mask.width - Math.ceil(mask.width / 2)
            height: mask.height
            color: "white"
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: image
        visible: image.status === Image.Ready
        blurEnabled: root.blurred
        blur: root.blurAmount
        blurMax: 48
        brightness: root.brightness
        saturation: root.saturation
        maskEnabled: root.radius > 0
        maskSource: mask
        autoPaddingEnabled: false
    }
}
