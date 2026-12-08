import QtQuick
import QtQuick.Effects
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
    readonly property string artistText: idle ? "" : bridge.artist
    readonly property string albumText: idle ? (expanded ? i18n("Player idle") : "") : bridge.album
    readonly property bool loopActive: !idle && bridge.loopStatus !== Mpris.LoopStatus.None
    readonly property bool shuffleActive: !idle && bridge.shuffleStatus === Mpris.ShuffleStatus.On

    // 标题字号由设置页控制，其余文字和控件按层级跟着变。
    // expanded 只用于顶栏弹出的大卡片；桌面卡片保持 74px 封面并同步显示音源标签与竖向指示器。
    readonly property int coverSize: expanded ? 96 : 74
    readonly property int coverRadius: Math.max(0, Math.min(Math.floor(coverSize / 2), Math.round(effRadius * (expanded ? 0.78 : 0.61))))
    readonly property int contentLeft: expanded ? 22 : 16
    readonly property int contentRight: expanded ? 22 : 16
    readonly property int contentTop: expanded ? 20 : 14
    readonly property int contentBottom: expanded ? 18 : 13
    readonly property int metaSpacing: expanded ? 3 : 2
    readonly property int artistFontSize: expanded ? Math.max(11, baseFontSize - 6) : Math.max(9, baseFontSize - 4)
    readonly property int albumFontSize: expanded ? Math.max(9, baseFontSize - 9) : Math.max(8, baseFontSize - 6)
    readonly property int timeFontSize: expanded ? Math.max(9, baseFontSize - 10) : Math.max(8, baseFontSize - 6)
    readonly property int progressMargin: expanded ? 6 : 7
    readonly property int progressGap: expanded ? 11 : 9
    readonly property int controlsMargin: expanded ? 7 : 6
    readonly property int controlsHeight: expanded ? 40 : 34
    readonly property int playDiameter: expanded ? 40 : 34
    readonly property int navButtonSize: expanded ? 30 : 27
    readonly property int navIconSize: 17
    readonly property int smallButtonSize: expanded ? 30 : 26
    readonly property int smallIconSize: expanded ? 17 : 15
    readonly property int volumeIconSize: expanded ? 15 : 14
    readonly property int volumeButtonSize: expanded ? 24 : 20
    readonly property int volumeTrackWidth: expanded ? 54 : 36
    readonly property int volumeGap: expanded ? 7 : 6

    CoverArt { id: sampler; source: card.hasArt ? card.bridge.artUrl : "" }
    readonly property color tint: sampler.valid ? ColorUtils.washTint(sampler.dominantColor, dark)
                                                : ColorUtils.washTint(highlight, dark)
    readonly property color accent: sampler.valid ? ColorUtils.accentFrom(sampler.dominantColor, dark)
                                                   : ColorUtils.accentFrom(highlight, dark)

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

    // ---- 背景：先将底色、模糊封面与渐变压暗层合成为一张图，再统一做一次抗锯齿圆角遮罩，
    // 彻底避免高亮封面像素从上层深色渐变的圆角边缘漏出形成锯齿白边 ----
    Item {
        id: bgComposite
        anchors.fill: parent
        visible: card.effRadius <= 0
        layer.enabled: card.effRadius > 0

        Rectangle {
            anchors.fill: parent
            color: card.dark ? Qt.rgba(0.085, 0.095, 0.115, 0.95) : Qt.rgba(0.94, 0.94, 0.95, 0.97)
        }
        MaskedImage {
            anchors.fill: parent
            radius: 0
            source: card.hasArt ? card.bridge.artUrl : ""
            blurred: true
            blurAmount: 0.9
            decodeSize: card.expanded ? 256 : 128
        }
        Rectangle {
            anchors.fill: parent
            visible: card.hasArt
            gradient: Gradient {
                GradientStop { position: 0.0; color: ColorUtils.alpha(card.tint, card.dark ? 0.93 : 0.90) }
                GradientStop { position: 0.28; color: ColorUtils.alpha(card.tint, card.dark ? 0.74 : 0.62) }
                GradientStop { position: 0.54; color: ColorUtils.alpha(card.tint, card.dark ? 0.50 : 0.40) }
                GradientStop { position: 0.80; color: ColorUtils.alpha(card.tint, card.dark ? 0.68 : 0.62) }
                GradientStop { position: 1.0; color: ColorUtils.alpha(card.tint, card.dark ? 0.92 : 0.93) }
            }
        }
    }
    Item {
        id: bgMask
        anchors.fill: parent
        visible: false
        layer.enabled: card.effRadius > 0
        layer.samples: 4

        Rectangle {
            anchors.fill: parent
            radius: card.effRadius
            antialiasing: true
            color: "white"
        }
    }
    MultiEffect {
        anchors.fill: parent
        source: bgComposite
        visible: card.effRadius > 0
        maskEnabled: true
        maskSource: bgMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1.0
        autoPaddingEnabled: false
    }
    Rectangle {
        anchors.fill: parent
        radius: card.effRadius
        antialiasing: true
        color: "transparent"
        border.width: 1
        border.color: ColorUtils.alpha(card.textColor, 0.10)
    }

    // ---- 内容 ----
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: card.contentLeft
        anchors.rightMargin: card.contentRight
        anchors.topMargin: card.contentTop
        anchors.bottomMargin: card.contentBottom
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.preferredHeight: Math.max(card.coverSize, metaColumn.implicitHeight)
            spacing: 0

            Item {
                Layout.preferredWidth: card.coverSize
                Layout.preferredHeight: card.coverSize
                Layout.alignment: Qt.AlignVCenter
                Rectangle {
                    anchors.fill: parent
                    radius: card.coverRadius
                    visible: !card.hasArt
                    color: ColorUtils.alpha(card.textColor, 0.09)
                }
                MaskedImage {
                    anchors.fill: parent
                    radius: card.coverRadius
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

            // 紧贴封面右侧、高度严格对齐封面的竖向音源指示器（单音源固定槽位防横向抖动）
            SourceIndicator {
                z: 3
                Layout.preferredWidth: slotWidth
                Layout.preferredHeight: card.coverSize
                Layout.alignment: Qt.AlignVCenter
                bridge: card.bridge
                dark: card.dark
                expanded: card.expanded
                accentColor: card.accent
                textColor: card.textColor
            }

            ColumnLayout {
                id: metaColumn
                Layout.fillWidth: true
                Layout.leftMargin: 0
                Layout.alignment: Qt.AlignVCenter
                spacing: card.metaSpacing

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
                    Layout.topMargin: card.showAppBadge ? 1 : 0
                    text: card.titleText
                    color: card.idle ? card.dimColor : card.textColor
                    font.pixelSize: card.baseFontSize
                    font.weight: Font.DemiBold
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    visible: !card.idle && card.artistText.length > 0
                    text: card.artistText
                    color: card.dimColor
                    font.pixelSize: card.artistFontSize
                    maximumLineCount: 1
                    elide: Text.ElideRight
                }
                Text {
                    Layout.fillWidth: true
                    visible: (card.expanded || card.height >= 165)
                        && card.showAlbum
                        && card.albumText.length > 0
                        && card.albumText !== card.titleText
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
            Layout.topMargin: card.progressMargin
            Layout.preferredHeight: Math.max(14, card.timeFontSize + 4)
            spacing: card.progressGap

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
                showKnob: !card.idle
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
            Layout.topMargin: card.controlsMargin
            Layout.preferredHeight: card.controlsHeight
            spacing: 1
            opacity: card.idle ? 0.38 : 1.0

            IconButton {
                iconSource: "assets/shuffle.svg"
                iconColor: card.shuffleActive ? card.textColor : card.faintColor
                hoverColor: card.hoverColor
                iconSize: card.smallIconSize
                buttonSize: card.smallButtonSize
                tooltip: i18n("Shuffle")
                onClicked: card.bridge.toggleShuffle()
            }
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
                circleColor: card.textColor
                iconColor: card.bgColor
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
            IconButton {
                iconSource: "assets/loop.svg"
                iconColor: card.loopActive ? card.textColor : card.faintColor
                hoverColor: card.hoverColor
                iconSize: card.smallIconSize
                buttonSize: card.smallButtonSize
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
                iconSize: card.volumeIconSize
                buttonSize: card.volumeButtonSize
                trackWidth: card.volumeTrackWidth
                gap: card.volumeGap
            }
        }
    }
}
