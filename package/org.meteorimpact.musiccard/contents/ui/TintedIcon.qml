import QtQuick
import QtQuick.Effects

// 单色 SVG 图标 + MultiEffect 着色，跟随主题文字色
Item {
    id: icon
    property url source
    property color color: "#ffffff"
    property int iconSize: 16

    implicitWidth: iconSize
    implicitHeight: iconSize

    Image {
        id: img
        anchors.fill: parent
        source: icon.source
        sourceSize: Qt.size(Math.max(8, icon.iconSize * 3), Math.max(8, icon.iconSize * 3))
        fillMode: Image.PreserveAspectFit
        visible: false
        smooth: true
        asynchronous: false
    }
    MultiEffect {
        anchors.fill: parent
        source: img
        colorization: 1.0
        colorizationColor: icon.color
        visible: img.status === Image.Ready
    }
}
