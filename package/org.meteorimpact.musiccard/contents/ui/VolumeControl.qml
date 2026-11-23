import QtQuick
import QtQuick.Layouts

// 音量：静音按钮 + 短滑杆
RowLayout {
    id: volume
    property var bridge
    property color iconColor: "#ffffff"
    property color fillColor: "#ffffff"
    property color trackColor: Qt.rgba(1, 1, 1, 0.22)
    property color hoverColor: Qt.rgba(1, 1, 1, 0.10)

    spacing: 6

    IconButton {
        iconSource: "assets/volume.svg"
        iconColor: volume.iconColor
        hoverColor: volume.hoverColor
        iconSize: 14
        buttonSize: 20
        tooltip: i18n("Mute / unmute")
        onClicked: volume.bridge.toggleMute()
    }
    SeekBar {
        Layout.preferredWidth: 36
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
