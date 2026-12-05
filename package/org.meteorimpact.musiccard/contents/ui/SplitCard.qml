import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "ColorUtils.js" as ColorUtils
import "Format.js" as Format

// 外观 C · 封面切块：左边满高封面，右边信息区；背景色跟随配色方案（深色=深底，浅色=浅底），
// 强调色（进度、播放键、循环/随机）来自封面主色。
Item {
    id: card
    property var bridge
    property var uiPalette
    property bool showAlbum: true
    property bool showVolume: true
    property int baseFontSize: 16
    property bool expanded: false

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
    readonly property string artistText: idle ? i18n("Player") : bridge.artist
    readonly property string detailArtistText: idle ? "" : bridge.artist
    readonly property string albumText: idle ? (expanded ? i18n("Player idle") : "") : bridge.album
    readonly property bool loopActive: !idle && bridge.loopStatus !== Mpris.LoopStatus.None
    readonly property bool shuffleActive: !idle && bridge.shuffleStatus === Mpris.ShuffleStatus.On

    // 标题字号由设置页控制，歌手名和时间跟着标题走。
    // expanded 只用于顶栏弹出的大卡片，桌面切块卡片保持原来的紧凑比例。
    readonly property int artistFontSize: Math.max(9, card.baseFontSize - 6)
    readonly property int albumFontSize: Math.max(9, card.baseFontSize - 9)
    readonly property int timeFontSize: expanded ? Math.max(9, card.baseFontSize - 10) : Math.max(8, card.baseFontSize - 6)
    readonly property int coverWidth: expanded ? Math.max(150, Math.round(width * 0.42)) : Math.max(132, Math.round(width * 0.40))
    readonly property int contentLeft: expanded ? 14 : 12
    readonly property int contentRight: expanded ? 14 : 12
    readonly property int contentTop: expanded ? 18 : 12
    readonly property int contentBottom: expanded ? 16 : 11
    readonly property int titleTopMargin: expanded ? 6 : 5
    readonly property int timesTopMargin: expanded ? 2 : 4
    readonly property int progressHeight: expanded ? 16 : 14
    readonly property int controlsTopMargin: expanded ? 5 : 7
    readonly property int controlsHeight: expanded ? 36 : 30
    readonly property int playDiameter: expanded ? 32 : 30
    readonly property int navButtonSize: 24
    readonly property int navIconSize: 15
    readonly property int smallButtonSize: 22
    readonly property int smallIconSize: 13
    readonly property int volumeIconSize: 14
    readonly property int volumeButtonSize: expanded ? 18 : 20
    readonly property int volumeTrackWidth: expanded ? 32 : 36
    readonly property int volumeGap: expanded ? 4 : 6

    CoverArt { id: sampler; source: card.hasArt ? card.bridge.artUrl : "" }
    readonly property color accent: sampler.valid ? ColorUtils.accentFrom(sampler.dominantColor, dark)
                                                  : ColorUtils.accentFrom(highlight, dark)
    readonly property color onAccent: ColorUtils.contrastOn(accent)

    // 底板：跟随系统配色（深/浅）
    Rectangle {
        anchors.fill: parent
        radius: 18
        color: card.bgColor
    }

    // 左侧封面
    Item {
        id: coverArea
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: card.coverWidth

        Rectangle {
            anchors.fill: parent
            visible: !card.hasArt
            color: ColorUtils.alpha(card.textColor, 0.05)
        }
        MaskedImage {
            anchors.fill: parent
            radius: 18
            maskMode: "left"
            source: card.hasArt ? card.bridge.artUrl : ""
            decodeSize: 512
        }
        TintedIcon {
            anchors.centerIn: parent
            visible: !card.hasArt
            source: "assets/note.svg"
            color: card.faintColor
            iconSize: 34
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: card.bridge.raisePlayer()
            onDoubleClicked: card.bridge.playPause()
        }
    }

    // 右侧信息区
    ColumnLayout {
        anchors.left: coverArea.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: card.contentLeft
        anchors.rightMargin: card.contentRight
        anchors.topMargin: card.contentTop
        anchors.bottomMargin: card.contentBottom
        spacing: 0

        PlayerKicker {
            visible: card.expanded
            Layout.fillWidth: true
            bridge: card.bridge
            faintColor: card.faintColor
            accentColor: card.accent
        }
        Text {
            Layout.fillWidth: true
            visible: !card.expanded
            text: card.artistText
            color: card.faintColor
            font.pixelSize: card.artistFontSize
            font.letterSpacing: 1.1
            maximumLineCount: 1
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            Layout.topMargin: card.titleTopMargin
            text: card.titleText
            color: card.idle ? card.dimColor : card.textColor
            font.pixelSize: card.baseFontSize
            font.weight: Font.DemiBold
            lineHeight: 1.22
            lineHeightMode: Text.ProportionalHeight
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            visible: card.expanded && !card.idle
            Layout.topMargin: 5
            text: card.detailArtistText
            color: card.dimColor
            font.pixelSize: card.artistFontSize
            maximumLineCount: 1
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            visible: card.expanded && card.showAlbum && card.albumText.length > 0
            Layout.topMargin: 2
            text: card.albumText
            color: card.faintColor
            font.pixelSize: card.albumFontSize
            maximumLineCount: 1
            elide: Text.ElideRight
        }

        Item { Layout.fillHeight: true }

        SeekBar {
            Layout.fillWidth: true
            Layout.preferredHeight: card.progressHeight
            implicitHeight: card.progressHeight
            value: card.bridge ? card.bridge.progress : 0
            fillColor: card.accent
            trackColor: ColorUtils.alpha(card.textColor, 0.14)
            showKnob: !(card.expanded && card.idle)
            interactive: !!(card.bridge && card.bridge.canSeek)
            onSeekStarted: card.bridge.beginSeek()
            onSeekMoved: (fraction) => card.bridge.previewSeek(fraction * card.bridge.lengthSec)
            onSeekFinished: (fraction) => card.bridge.commitSeek(fraction * card.bridge.lengthSec)
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: card.timesTopMargin
            spacing: 0
            Text {
                text: Format.time(card.bridge ? card.bridge.positionSec : 0)
                color: card.faintColor
                font.pixelSize: card.timeFontSize
            }
            Item { Layout.fillWidth: true }
            Text {
                text: Format.time(card.bridge ? card.bridge.lengthSec : 0)
                color: card.faintColor
                font.pixelSize: card.timeFontSize
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: card.controlsTopMargin
            Layout.preferredHeight: card.controlsHeight
            spacing: 0
            opacity: card.expanded && card.idle ? 0.38 : 1.0

            IconButton {
                iconSource: "assets/prev.svg"
                iconColor: card.dimColor
                hoverColor: card.hoverColor
                iconSize: card.navIconSize
                buttonSize: card.navButtonSize
                tooltip: i18n("Previous")
                enabled: !!(card.bridge && card.bridge.canGoPrevious)
                onClicked: card.bridge.previous()
            }
            PlayButton {
                Layout.preferredWidth: card.playDiameter
                Layout.preferredHeight: card.playDiameter
                diameter: card.playDiameter
                bridge: card.bridge
                circleColor: card.accent
                iconColor: card.onAccent
            }
            IconButton {
                iconSource: "assets/next.svg"
                iconColor: card.dimColor
                hoverColor: card.hoverColor
                iconSize: card.navIconSize
                buttonSize: card.navButtonSize
                tooltip: i18n("Next")
                enabled: !!(card.bridge && card.bridge.canGoNext)
                onClicked: card.bridge.next()
            }
            Item { Layout.fillWidth: true }
            IconButton {
                iconSource: "assets/shuffle.svg"
                iconColor: card.shuffleActive ? card.accent : card.faintColor
                hoverColor: card.hoverColor
                iconSize: card.smallIconSize
                buttonSize: card.smallButtonSize
                tooltip: i18n("Shuffle")
                onClicked: card.bridge.toggleShuffle()
            }
            IconButton {
                iconSource: "assets/loop.svg"
                iconColor: card.loopActive ? card.accent : card.faintColor
                hoverColor: card.hoverColor
                iconSize: card.smallIconSize
                buttonSize: card.smallButtonSize
                tooltip: card.loopActive ? i18n("Loop: on") : i18n("Loop: off")
                onClicked: card.bridge.cycleLoop()
            }
            VolumeControl {
                visible: card.showVolume
                Layout.alignment: Qt.AlignVCenter
                Layout.leftMargin: card.expanded ? 0 : 2
                bridge: card.bridge
                iconColor: card.faintColor
                fillColor: card.accent
                trackColor: ColorUtils.alpha(card.textColor, 0.16)
                hoverColor: card.hoverColor
                iconSize: card.volumeIconSize
                buttonSize: card.volumeButtonSize
                trackWidth: card.volumeTrackWidth
                gap: card.volumeGap
            }
        }
    }
}
