import QtQuick
import QtQuick.Layouts
import "ColorUtils.js" as ColorUtils

// 卡片顶部的紧凑音源胶囊标签（桌面小组件与顶栏展开大卡片共用）：
// 采用克制的小字号与紧凑内边距（不叠加字体自带行高留白），避免抢占下方歌名视觉重心。
RowLayout {
    id: kicker
    property var bridge
    property bool dark: true
    property bool expanded: false
    property color textColor: "#ffffff"
    property color faintColor: Qt.rgba(1, 1, 1, 0.46)
    property color accentColor: "#ffffff"
    property int fontSize: 8

    spacing: 0

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property string playerName: {
        if (kicker.idle) {
            return i18n("No player available");
        }
        return (bridge.identity && bridge.identity.length > 0) ? bridge.identity : i18n("Player");
    }

    readonly property int padH: expanded ? 5 : 4
    readonly property int pillHeight: expanded ? 14 : 13
    readonly property color pillBg: idle
        ? ColorUtils.alpha(textColor, dark ? 0.08 : 0.07)
        : ColorUtils.alpha(accentColor, dark ? 0.15 : 0.12)
    readonly property color pillFg: idle ? faintColor : accentColor

    Rectangle {
        id: badge
        Layout.alignment: Qt.AlignVCenter
        Layout.maximumWidth: Math.max(48, kicker.width)
        implicitWidth: Math.min(Math.max(48, kicker.width), Math.ceil(label.implicitWidth) + kicker.padH * 2)
        implicitHeight: kicker.pillHeight
        radius: 3.5
        color: kicker.pillBg

        Behavior on color { ColorAnimation { duration: 160 } }

        Text {
            id: label
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: kicker.padH
            anchors.rightMargin: kicker.padH
            anchors.verticalCenter: parent.verticalCenter
            text: kicker.playerName
            color: kicker.pillFg
            font.pixelSize: kicker.fontSize
            font.weight: Font.Medium
            font.letterSpacing: 0.4
            font.capitalization: Font.AllUppercase
            maximumLineCount: 1
            elide: Text.ElideRight

            Behavior on color { ColorAnimation { duration: 160 } }
        }

        MouseArea {
            anchors.fill: parent
            enabled: !kicker.idle && !!(kicker.bridge && kicker.bridge.canRaise)
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: kicker.bridge.raisePlayer()
        }
    }

    Item { Layout.fillWidth: true }
}
