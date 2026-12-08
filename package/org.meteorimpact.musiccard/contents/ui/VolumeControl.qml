import QtQuick
import QtQuick.Layouts

// 音量：静音按钮 + 短滑杆。
// 用 MouseArea(acceptedButtons: Qt.NoButton) 接管滚轮，兼容 Wayland 触控板/鼠标等所有指针设备，
// 并阻止滚轮事件继续冒泡到整张卡片的音源切换滚轮层。
Item {
    id: volume
    property var bridge
    property color iconColor: "#ffffff"
    property color fillColor: "#ffffff"
    property color trackColor: Qt.rgba(1, 1, 1, 0.22)
    property color hoverColor: Qt.rgba(1, 1, 1, 0.10)
    property int iconSize: 14
    property int buttonSize: 20
    property int trackWidth: 36
    property int gap: 6

    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(volume.buttonSize, row.implicitHeight)

    MouseArea {
        anchors.fill: parent
        anchors.margins: -3
        acceptedButtons: Qt.NoButton
        onWheel: (wheel) => {
            const raw = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : -wheel.angleDelta.x;
            const dy = (raw !== 0 ? raw : wheel.pixelDelta.y) * (wheel.inverted ? -1 : 1);
            if (volume.bridge && dy !== 0) {
                volume.bridge.changeVolume(dy > 0 ? 0.05 : -0.05);
            }
            wheel.accepted = true;
        }
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: volume.gap

        IconButton {
            iconSource: "assets/volume.svg"
            iconColor: volume.iconColor
            hoverColor: volume.hoverColor
            iconSize: volume.iconSize
            buttonSize: volume.buttonSize
            tooltip: i18n("Mute / unmute")
            onClicked: volume.bridge.toggleMute()
        }
        SeekBar {
            Layout.preferredWidth: volume.trackWidth
            Layout.preferredHeight: 14
            implicitHeight: 14
            value: volume.bridge ? volume.bridge.volume : 0
            fillColor: volume.fillColor
            trackColor: volume.trackColor
            showKnob: false
            onSeekMoved: (fraction) => volume.bridge.setVolume(fraction)
            onSeekFinished: (fraction) => volume.bridge.setVolume(fraction)
        }
    }
}
