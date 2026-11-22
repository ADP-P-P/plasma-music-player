import QtQuick

// 进度条：可点、可拖，拖动时先发 preview 再 commit
Item {
    id: bar
    property real value: 0
    property color fillColor: "#ffffff"
    property color trackColor: Qt.rgba(1, 1, 1, 0.22)
    property bool interactive: true
    property real trackHeight: 3
    property real knobSize: 9
    property bool showKnob: true

    signal seekStarted()
    signal seekMoved(real fraction)
    signal seekFinished(real fraction)

    implicitWidth: 100
    implicitHeight: 16

    function fractionAt(x) {
        return Math.max(0, Math.min(1, x / Math.max(1, area.width)));
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: bar.trackHeight
        radius: height / 2
        color: bar.trackColor
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, Math.min(1, bar.value)) * parent.width
        height: bar.trackHeight
        radius: height / 2
        color: bar.fillColor
    }
    Rectangle {
        visible: bar.showKnob
        width: bar.knobSize
        height: bar.knobSize
        radius: width / 2
        color: bar.fillColor
        x: Math.max(0, Math.min(parent.width - width, Math.max(0, Math.min(1, bar.value)) * parent.width - width / 2))
        anchors.verticalCenter: parent.verticalCenter
    }
    MouseArea {
        id: area
        anchors.fill: parent
        anchors.topMargin: -3
        anchors.bottomMargin: -3
        enabled: bar.interactive
        cursorShape: Qt.PointingHandCursor
        preventStealing: true
        onPressed: (mouse) => {
            bar.seekStarted();
            bar.seekMoved(bar.fractionAt(mouse.x));
        }
        onPositionChanged: (mouse) => {
            if (pressed) {
                bar.seekMoved(bar.fractionAt(mouse.x));
            }
        }
        onReleased: (mouse) => {
            bar.seekFinished(bar.fractionAt(mouse.x));
        }
    }
}
