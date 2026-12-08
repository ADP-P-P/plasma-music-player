import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.mpris as Mpris
import "ColorUtils.js" as ColorUtils
import "Format.js" as Format

// 外观 C · 封面切块：左边满高封面，封面右侧紧贴竖向音源指示器，右边信息区；
// 背景色跟随配色方案（深色=深底，浅色=浅底），强调色来自封面主色。
Item {
    id: card
    property var bridge
    property var uiPalette
    property int cardRadius: 18
    property bool showAppBadge: true
    property bool showAlbum: true
    property bool showVolume: true
    property int baseFontSize: 16
    property bool expanded: false

    readonly property int effRadius: Math.max(0, Math.min(card.cardRadius, Math.floor(Math.min(width, height) / 2)))

    readonly property bool dark: uiPalette ? uiPalette.dark : ColorUtils.isDark(Kirigami.Theme.backgroundColor)
    readonly property color textColor: uiPalette ? uiPalette.text : Kirigami.Theme.textColor
    readonly property color bgColor: uiPalette ? uiPalette.bg : Kirigami.Theme.backgroundColor
    readonly property color highlight: uiPalette ? uiPalette.highlight : Kirigami.Theme.highlightColor
    readonly property color dimColor: ColorUtils.alpha(textColor, 0.72)
    readonly property color faintColor: ColorUtils.alpha(textColor, 0.45)
    readonly property color hoverColor: ColorUtils.alpha(textColor, 0.10)

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property bool hasArt: !idle && bridge.artUrl.length > 0
    readonly property string titleText: idle ? i18n("Nothing playing") : bridge.track
    readonly property string detailArtistText: idle ? "" : bridge.artist
    readonly property string albumText: idle ? (expanded ? i18n("Player idle") : "") : bridge.album
    readonly property bool loopActive: !idle && bridge.loopStatus !== Mpris.LoopStatus.None
    readonly property bool shuffleActive: !idle && bridge.shuffleStatus === Mpris.ShuffleStatus.On

    // 标题字号由设置页控制，歌手名和时间跟着标题走。
    // expanded 只用于顶栏弹出的大卡片，桌面切块卡片保持紧凑比例，并同步展示音源标签与指示器。
    readonly property int artistFontSize: Math.max(9, card.baseFontSize - 6)
    readonly property int albumFontSize: Math.max(9, card.baseFontSize - 9)
    readonly property int timeFontSize: expanded ? Math.max(9, card.baseFontSize - 10) : Math.max(8, card.baseFontSize - 6)
    readonly property int coverWidth: expanded ? Math.max(148, Math.round(width * 0.40)) : Math.max(108, Math.round(width * 0.38))
    readonly property int contentRight: expanded ? 14 : (width < 330 ? 10 : 12)
    readonly property int rightRoom: Math.max(120, width - coverWidth - (expanded ? 20 : 18) - contentRight)
    readonly property bool tightControls: rightRoom < 184
    readonly property int contentTop: expanded ? 16 : 11
    readonly property int contentBottom: expanded ? 15 : 10
    readonly property int titleTopMargin: expanded ? 6 : 4
    readonly property int timesTopMargin: expanded ? 2 : 3
    readonly property int progressHeight: expanded ? 16 : 14
    readonly property int controlsTopMargin: expanded ? 5 : 5
    readonly property int controlsHeight: expanded ? 36 : 30
    readonly property int playDiameter: expanded ? 32 : (tightControls ? 28 : 30)
    readonly property int navButtonSize: tightControls ? 21 : 24
    readonly property int navIconSize: tightControls ? 14 : 15
    readonly property int smallButtonSize: tightControls ? 20 : 22
    readonly property int smallIconSize: tightControls ? 12 : 13
    readonly property int volumeIconSize: 14
    readonly property int volumeButtonSize: expanded ? 18 : (tightControls ? 18 : 20)
    readonly property int volumeGap: expanded ? 4 : (tightControls ? 3 : 6)
    readonly property int controlsFixedWidth: navButtonSize * 2 + playDiameter + smallButtonSize * 2 + volumeButtonSize + volumeGap + (expanded ? 0 : 2)
    readonly property int volumeTrackWidth: Math.max(16, Math.min(expanded ? 34 : 36, rightRoom - controlsFixedWidth - 4))

    CoverArt { id: sampler; source: card.hasArt ? card.bridge.artUrl : "" }
    readonly property color accent: sampler.valid ? ColorUtils.accentFrom(sampler.dominantColor, dark)
                                                  : ColorUtils.accentFrom(highlight, dark)
    readonly property color onAccent: ColorUtils.contrastOn(accent)

    // 底板：跟随系统配色（深/浅）
    Rectangle {
        anchors.fill: parent
        radius: card.effRadius
        color: card.bgColor
    }

    // 除音量控件外，卡片其余区域滚轮切换聚焦应用（用 MouseArea 兼容 Wayland 下所有指针设备类型）
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: (wheel) => {
            const raw = wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : -wheel.angleDelta.x;
            const dy = (raw !== 0 ? raw : wheel.pixelDelta.y) * (wheel.inverted ? -1 : 1);
            if (card.bridge && dy !== 0) {
                card.bridge.wheelSwitch(dy);
            }
            wheel.accepted = true;
        }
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
            topLeftRadius: card.effRadius
            bottomLeftRadius: card.effRadius
            topRightRadius: 0
            bottomRightRadius: 0
            color: ColorUtils.alpha(card.textColor, 0.05)
        }
        MaskedImage {
            anchors.fill: parent
            radius: card.effRadius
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

    // 封面右侧竖向音源指示器（高度与封面对齐，单音源固定占位防抖）
    SourceIndicator {
        id: sourceIndicator
        z: 3
        anchors.left: coverArea.right
        anchors.top: coverArea.top
        anchors.bottom: coverArea.bottom
        bridge: card.bridge
        dark: card.dark
        expanded: card.expanded
        accentColor: card.accent
        textColor: card.textColor
    }

    // 右侧信息区
    ColumnLayout {
        anchors.left: sourceIndicator.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.leftMargin: 0
        anchors.rightMargin: card.contentRight
        anchors.topMargin: card.contentTop
        anchors.bottomMargin: card.contentBottom
        spacing: 0

        PlayerKicker {
            visible: card.showAppBadge
            Layout.fillWidth: true
            bridge: card.bridge
            dark: card.dark
            expanded: card.expanded
            textColor: card.textColor
            faintColor: card.faintColor
            accentColor: card.accent
        }
        Text {
            Layout.fillWidth: true
            Layout.topMargin: card.showAppBadge ? card.titleTopMargin : 0
            text: card.titleText
            color: card.idle ? card.dimColor : card.textColor
            font.pixelSize: card.baseFontSize
            font.weight: Font.DemiBold
            lineHeight: 1.20
            lineHeightMode: Text.ProportionalHeight
            wrapMode: Text.Wrap
            maximumLineCount: (!card.expanded && card.height < 170) ? 1 : 2
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            visible: !card.idle && card.detailArtistText.length > 0
            Layout.topMargin: card.expanded ? 4 : 3
            text: card.detailArtistText
            color: card.dimColor
            font.pixelSize: card.artistFontSize
            maximumLineCount: 1
            elide: Text.ElideRight
        }
        Text {
            Layout.fillWidth: true
            visible: (card.expanded || card.height >= 175)
                && card.showAlbum
                && card.albumText.length > 0
                && card.albumText !== card.titleText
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
            showKnob: !card.idle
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
            opacity: card.idle ? 0.38 : 1.0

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
