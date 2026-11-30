import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "ColorUtils.js" as ColorUtils
import "Format.js" as Format

// 外观 A · 封面晕染：整张封面模糊铺底，再用封面主色的 HSL 归一化结果叠加，
// 深色主题取暗 L、浅色主题取亮 L，所以两种配色方案下文字对比都不会翻车。
Item {
    id: card
    property var bridge
    property var uiPalette
    property bool showAlbum: true
    property bool showVolume: true
    property int baseFontSize: 16

    readonly property bool dark: palette ? uiPalette.dark : ColorUtils.isDark(Kirigami.Theme.backgroundColor)
    readonly property color textColor: palette ? uiPalette.text : Kirigami.Theme.textColor
    readonly property color bgColor: palette ? uiPalette.bg : Kirigami.Theme.backgroundColor
    readonly property color highlight: palette ? uiPalette.highlight : Kirigami.Theme.highlightColor
    readonly property color dimColor: ColorUtils.alpha(textColor, 0.72)
    readonly property color faintColor: ColorUtils.alpha(textColor, 0.45)
    readonly property color hoverColor: ColorUtils.alpha(textColor, 0.10)

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property bool hasArt: !idle && bridge.artUrl.length > 0
    readonly property string titleText: idle ? i18n("Nothing playing") : bridge.track
    readonly property string artistText: idle ? i18n("No player available") : bridge.artist
    readonly property string albumText: idle ? "" : bridge.album
    readonly property bool loopActive: !idle && bridge.loopStatus !== Mpris.LoopStatus.None
    readonly property bool shuffleActive: !idle && bridge.shuffleStatus === Mpris.ShuffleStatus.On

    // 标题字号由设置页控制，其余文字按层级跟着变
    readonly property int artistFontSize: Math.max(9, card.baseFontSize - 4)
    readonly property int albumFontSize: Math.max(8, card.baseFontSize - 6)
    readonly property int timeFontSize: Math.max(8, card.baseFontSize - 6)

    CoverArt { id: sampler; source: card.hasArt ? card.bridge.artUrl : "" }
    readonly property color tint: sampler.valid ? ColorUtils.washTint(sampler.dominantColor, dark)
                                                : ColorUtils.washTint(highlight, dark)

    // ---- 背景 ----
    Rectangle {
        anchors.fill: parent
        radius: 18
        color: card.dark ? Qt.rgba(0.085, 0.095, 0.115, 0.95) : Qt.rgba(0.94, 0.94, 0.95, 0.97)
    }
    MaskedImage {
        anchors.fill: parent
        radius: 18
        source: card.hasArt ? card.bridge.artUrl : ""
        blurred: true
        blurAmount: 0.9
        decodeSize: 128
    }
    Rectangle {
        anchors.fill: parent
        radius: 18
        visible: card.hasArt
        gradient: Gradient {
            GradientStop { position: 0.0; color: ColorUtils.alpha(card.tint, card.dark ? 0.93 : 0.90) }
            GradientStop { position: 0.28; color: ColorUtils.alpha(card.tint, card.dark ? 0.74 : 0.62) }
            GradientStop { position: 0.54; color: ColorUtils.alpha(card.tint, card.dark ? 0.50 : 0.40) }
            GradientStop { position: 0.80; color: ColorUtils.alpha(card.tint, card.dark ? 0.68 : 0.62) }
            GradientStop { position: 1.0; color: ColorUtils.alpha(card.tint, card.dark ? 0.92 : 0.93) }
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: 18
        color: "transparent"
        border.width: 1
        border.color: ColorUtils.alpha(card.textColor, 0.10)
    }

    // ---- 内容 ----
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        anchors.topMargin: 15
        anchors.bottomMargin: 14
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: 74
            spacing: 13

            Item {
                Layout.preferredWidth: 74
                Layout.preferredHeight: 74
                Rectangle {
                    anchors.fill: parent
                    radius: 11
                    visible: !card.hasArt
                    color: ColorUtils.alpha(card.textColor, 0.09)
                }
                MaskedImage {
                    anchors.fill: parent
                    radius: 11
                    source: card.hasArt ? card.bridge.artUrl : ""
                }
                TintedIcon {
                    anchors.centerIn: parent
                    visible: !card.hasArt
                    source: "assets/note.svg"
                    color: card.faintColor
                    iconSize: 26
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.bridge.raisePlayer()
                    onDoubleClicked: card.bridge.playPause()
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: 5

                Text {
                    Layout.fillWidth: true
                    text: card.titleText
                    color: card.idle ? card.dimColor : card.textColor
                    font.pixelSize: card.baseFontSize
                    font.weight: Font.DemiBold
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    text: card.artistText
                    color: card.dimColor
                    font.pixelSize: card.artistFontSize
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    visible: card.showAlbum && card.albumText.length > 0 && card.albumText !== card.titleText
                    text: card.albumText
                    color: card.faintColor
                    font.pixelSize: card.albumFontSize
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
            }
        }

        Item { Layout.fillHeight: true }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 9
            Layout.preferredHeight: Math.max(14, card.timeFontSize + 4)
            spacing: 9

            Text {
                text: Format.time(card.bridge ? card.bridge.positionSec : 0)
                color: card.faintColor
                font.pixelSize: card.timeFontSize
                Layout.alignment: Qt.AlignVCenter
            }
            SeekBar {
                Layout.fillWidth: true
                value: card.bridge ? card.bridge.progress : 0
                fillColor: card.textColor
                trackColor: ColorUtils.alpha(card.textColor, 0.22)
                interactive: !!(card.bridge && card.bridge.canSeek)
                onSeekStarted: card.bridge.beginSeek()
                onSeekMoved: (fraction) => card.bridge.previewSeek(fraction * card.bridge.lengthSec)
                onSeekFinished: (fraction) => card.bridge.commitSeek(fraction * card.bridge.lengthSec)
            }
            Text {
                text: Format.time(card.bridge ? card.bridge.lengthSec : 0)
                color: card.faintColor
                font.pixelSize: card.timeFontSize
                Layout.alignment: Qt.AlignVCenter
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: 8
            Layout.preferredHeight: 34
            spacing: 1

            IconButton {
                iconSource: "assets/shuffle.svg"
                iconColor: card.shuffleActive ? card.textColor : card.faintColor
                hoverColor: card.hoverColor
                tooltip: i18n("Shuffle")
                onClicked: card.bridge.toggleShuffle()
            }
            IconButton {
                iconSource: "assets/prev.svg"
                iconColor: card.dimColor
                hoverColor: card.hoverColor
                iconSize: 17
                buttonSize: 27
                tooltip: i18n("Previous")
                enabled: !!(card.bridge && card.bridge.canGoPrevious)
                onClicked: card.bridge.previous()
            }
            PlayButton {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                diameter: 34
                bridge: card.bridge
                circleColor: card.textColor
                iconColor: card.bgColor
            }
            IconButton {
                iconSource: "assets/next.svg"
                iconColor: card.dimColor
                hoverColor: card.hoverColor
                iconSize: 17
                buttonSize: 27
                tooltip: i18n("Next")
                enabled: !!(card.bridge && card.bridge.canGoNext)
                onClicked: card.bridge.next()
            }
            IconButton {
                iconSource: "assets/loop.svg"
                iconColor: card.loopActive ? card.textColor : card.faintColor
                hoverColor: card.hoverColor
                tooltip: card.loopActive ? i18n("Loop: on") : i18n("Loop: off")
                onClicked: card.bridge.cycleLoop()
            }
            Item { Layout.fillWidth: true }
            VolumeControl {
                visible: card.showVolume
                Layout.alignment: Qt.AlignVCenter
                bridge: card.bridge
                iconColor: card.faintColor
                fillColor: card.textColor
                trackColor: ColorUtils.alpha(card.textColor, 0.22)
                hoverColor: card.hoverColor
            }
        }
    }
}
