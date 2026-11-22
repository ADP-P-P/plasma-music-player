import QtQuick

import org.kde.plasma.components as PlasmaComponents3

// 圆形图标按钮：悬停高亮 + tooltip
Item {
    id: button
    property url iconSource
    property color iconColor: "#ffffff"
    property color hoverColor: Qt.rgba(1, 1, 1, 0.10)
    property int iconSize: 15
    property int buttonSize: 26
    property string tooltip: ""

    signal clicked()

    implicitWidth: buttonSize
    implicitHeight: buttonSize
    opacity: enabled ? 1.0 : 0.35

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: button.enabled && hover.hovered ? button.hoverColor : "transparent"
        Behavior on color { ColorAnimation { duration: 90 } }
    }
    TintedIcon {
        anchors.centerIn: parent
        source: button.iconSource
        color: button.iconColor
        iconSize: button.iconSize
    }
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: button.enabled
        onClicked: button.clicked()
    }
    PlasmaComponents3.ToolTip {
        text: button.tooltip
        visible: button.enabled && hover.hovered && button.tooltip.length > 0
        delay: 500
    }
}
