import QtQuick
import QtQuick.Layouts

// 展开大卡片顶部的播放器与播放状态行。桌面卡片不显示这个组件。
RowLayout {
    id: kicker
    property var bridge
    property color faintColor: Qt.rgba(1, 1, 1, 0.46)
    property color accentColor: "#ffffff"
    property int fontSize: 9

    spacing: 6

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property string playerName: {
        if (kicker.idle) {
            return i18n("No player available");
        }
        return (bridge.identity && bridge.identity.length > 0) ? bridge.identity : i18n("Player");
    }
    readonly property string stateText: kicker.idle ? "" : (bridge.playing ? i18n("Playing") : i18n("Paused"))

    Rectangle {
        visible: !kicker.idle
        Layout.alignment: Qt.AlignVCenter
        width: 5
        height: 5
        radius: 2.5
        color: kicker.accentColor
    }
    Text {
        Layout.maximumWidth: Math.max(80, kicker.width - 96)
        text: kicker.playerName
        color: kicker.faintColor
        font.pixelSize: kicker.fontSize
        font.letterSpacing: 1.1
        font.capitalization: Font.AllUppercase
        maximumLineCount: 1
        elide: Text.ElideRight
    }
    Text {
        visible: !kicker.idle
        text: "·"
        color: kicker.faintColor
        font.pixelSize: kicker.fontSize
    }
    Text {
        visible: !kicker.idle
        text: kicker.stateText
        color: kicker.faintColor
        font.pixelSize: kicker.fontSize
        font.capitalization: Font.AllUppercase
        maximumLineCount: 1
    }
    Item { Layout.fillWidth: true }
}