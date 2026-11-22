import QtQuick

// 实心圆形播放/暂停键
Item {
    id: play
    property var bridge
    property color circleColor: "#ffffff"
    property color iconColor: "#111316"
    property int diameter: 34

    implicitWidth: diameter
    implicitHeight: diameter

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: play.circleColor
        opacity: hover.hovered ? 0.86 : 1.0
        Behavior on opacity { NumberAnimation { duration: 90 } }
    }
    TintedIcon {
        anchors.centerIn: parent
        source: (play.bridge && play.bridge.playing) ? "assets/pause.svg" : "assets/play.svg"
        color: play.iconColor
        iconSize: Math.round(play.diameter * 0.44)
    }
    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: play.bridge ? play.bridge.canControl : false
        onClicked: play.bridge.playPause()
    }
}
