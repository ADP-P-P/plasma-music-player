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
    property int iconSize: 14
    property int buttonSize: 20
    property int trackWidth: 36
    property int gap: 6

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
