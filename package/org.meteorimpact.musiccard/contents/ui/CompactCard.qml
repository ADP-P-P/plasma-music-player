import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "ColorUtils.js" as ColorUtils

// 面板紧凑条（只用 A 的语言）：封面 + 标题 + 上一首/播放/下一首，底部一条 2px 进度
Item {
    id: compact
    property var bridge
    property var uiPalette

    readonly property bool dark: palette ? uiPalette.dark : ColorUtils.isDark(Kirigami.Theme.backgroundColor)
    readonly property color textColor: palette ? uiPalette.text : Kirigami.Theme.textColor
    readonly property color bgColor: palette ? uiPalette.bg : Kirigami.Theme.backgroundColor
    readonly property color faintColor: ColorUtils.alpha(textColor, 0.55)
    readonly property color hoverColor: ColorUtils.alpha(textColor, 0.12)

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property bool hasArt: !idle && bridge.artUrl.length > 0
    readonly property string titleText: idle ? i18n("Nothing playing") : bridge.track

    implicitWidth: 246
    implicitHeight: 40

    Rectangle {
        anchors.fill: parent
        radius: 11
        color: ColorUtils.alpha(textColor, 0.07)
        border.width: 1
        border.color: ColorUtils.alpha(textColor, 0.06)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 7
        anchors.rightMargin: 7
        anchors.topMargin: 5
        anchors.bottomMargin: 7
        spacing: 8

        Item {
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            Rectangle {
                anchors.fill: parent
                radius: 7
                visible: !compact.hasArt
                color: ColorUtils.alpha(compact.textColor, 0.08)
            }
            MaskedImage {
                anchors.fill: parent
                radius: 7
                source: compact.hasArt ? compact.bridge.artUrl : ""
                decodeSize: 64
            }
            TintedIcon {
                anchors.centerIn: parent
                visible: !compact.hasArt
                source: "assets/note.svg"
                color: compact.faintColor
                iconSize: 14
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            text: compact.titleText
            color: compact.idle ? compact.faintColor : compact.textColor
            font.pixelSize: 12
            font.weight: Font.DemiBold
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        IconButton {
            iconSource: "assets/prev.svg"
            iconColor: compact.faintColor
            hoverColor: compact.hoverColor
            iconSize: 12
            buttonSize: 21
            tooltip: i18n("Previous")
            enabled: !!(compact.bridge && compact.bridge.canGoPrevious)
            onClicked: compact.bridge.previous()
        }
        Item {
            Layout.preferredWidth: 25
            Layout.preferredHeight: 25
            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: compact.idle ? ColorUtils.alpha(compact.textColor, 0.18) : compact.textColor
            }
            TintedIcon {
                anchors.centerIn: parent
                source: (compact.bridge && compact.bridge.playing) ? "assets/pause.svg" : "assets/play.svg"
                color: compact.bgColor
                iconSize: 12
                opacity: compact.idle ? 0.5 : 1.0
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                enabled: compact.bridge && compact.bridge.canControl
                onClicked: compact.bridge.playPause()
            }
        }
        IconButton {
            iconSource: "assets/next.svg"
            iconColor: compact.faintColor
            hoverColor: compact.hoverColor
            iconSize: 12
            buttonSize: 21
            tooltip: i18n("Next")
            enabled: !!(compact.bridge && compact.bridge.canGoNext)
            onClicked: compact.bridge.next()
        }
    }

    // 底部进度线
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        anchors.bottomMargin: 1
        height: 2
        radius: 1
        color: ColorUtils.alpha(textColor, 0.13)
        visible: !compact.idle
    }
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 1
        anchors.bottomMargin: 1
        width: Math.max(0, Math.min(1, compact.bridge ? compact.bridge.progress : 0)) * Math.max(0, parent.width - 2)
        height: 2
        radius: 1
        color: compact.textColor
        visible: !compact.idle
    }
}
