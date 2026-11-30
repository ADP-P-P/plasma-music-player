import QtQuick
import QtQuick.Layouts

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

import "ColorUtils.js" as ColorUtils

PlasmoidItem {
    id: root

    // 自己画卡片，不要 Plasma 的底板
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    // 主题色板：一次算好传给两种外观，深/浅配色自动切换
    readonly property var uiPalette: ({
        text: Kirigami.Theme.textColor,
        bg: Kirigami.Theme.backgroundColor,
        highlight: Kirigami.Theme.highlightColor,
        dark: ColorUtils.isDark(Kirigami.Theme.backgroundColor)
    })

    readonly property string style: Plasmoid.configuration.style === "split" ? "split" : "wash"
    readonly property bool showAlbum: Plasmoid.configuration.showAlbum !== false
    readonly property bool showVolume: Plasmoid.configuration.showVolume !== false
    // 顶栏紧凑条自己的显示开关，和桌面卡片互不影响
    readonly property bool panelShowCover: Plasmoid.configuration.panelShowCover !== false
    readonly property bool panelShowTitle: Plasmoid.configuration.panelShowTitle !== false
    readonly property bool panelShowPrevNext: Plasmoid.configuration.panelShowPrevNext !== false
    readonly property bool panelShowProgress: Plasmoid.configuration.panelShowProgress !== false
    readonly property bool panelShowBackground: Plasmoid.configuration.panelShowBackground !== false

    // 顶栏紧凑条的尺寸设置。autoLayout 打开时保持原来的高度自适应；
    // 关闭后使用下面的像素值，具体在设置页里调。
    readonly property bool panelAutoLayout: Plasmoid.configuration.panelAutoLayout !== false
    readonly property int panelWidth: root.clampInt(Plasmoid.configuration.panelWidth, 240, 120, 400)
    readonly property bool panelFontAuto: Plasmoid.configuration.panelFontAuto !== false
    readonly property int panelFontSize: root.clampInt(Plasmoid.configuration.panelFontSize, 13, 10, 24)
    readonly property int panelCoverSize: root.clampInt(Plasmoid.configuration.panelCoverSize, 28, 16, 40)
    readonly property int panelButtonSize: root.clampInt(Plasmoid.configuration.panelButtonSize, 27, 16, 36)
    readonly property int panelPadding: root.clampInt(Plasmoid.configuration.panelPadding, 6, 2, 12)
    readonly property int panelCoverGap: root.clampInt(Plasmoid.configuration.panelCoverGap, 7, 0, 16)
    readonly property int panelTitleGap: root.clampInt(Plasmoid.configuration.panelTitleGap, 7, 0, 16)
    readonly property int panelButtonGap: root.clampInt(Plasmoid.configuration.panelButtonGap, 7, 0, 12)

    // 桌面卡片独立设置：字号和默认尺寸，和顶栏互不影响
    readonly property int desktopFontSize: root.clampInt(Plasmoid.configuration.desktopFontSize, 16, 12, 20)
    readonly property int desktopWidth: root.clampInt(Plasmoid.configuration.desktopWidth, 360, 300, 600)
    readonly property int desktopHeight: root.clampInt(Plasmoid.configuration.desktopHeight, 180, 150, 360)

    PlayerBridge { id: playerBridge }

    toolTipMainText: playerBridge.hasPlayer ? playerBridge.track : i18n("Nothing playing")
    toolTipSubText: playerBridge.hasPlayer
        ? (playerBridge.artist + (playerBridge.album.length > 0 ? " · " + playerBridge.album : ""))
        : i18n("No player available")

    preferredRepresentation: Plasmoid.formFactor === PlasmaCore.Types.Planar
        ? fullRepresentation
        : compactRepresentation

    // 右键菜单：一键换外观 / 打开播放器 / 播放暂停
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: root.style === "split" ? i18n("Switch to cover wash") : i18n("Switch to cover split")
            icon.name: "view-split-left-right"
            onTriggered: root.toggleStyle()
        },
        PlasmaCore.Action {
            text: i18n("Open player window")
            icon.name: "window-new"
            enabled: playerBridge.hasPlayer && playerBridge.canRaise
            onTriggered: playerBridge.raisePlayer()
        },
        PlasmaCore.Action {
            text: playerBridge.playing ? i18n("Pause") : i18n("Play")
            icon.name: playerBridge.playing ? "media-playback-pause" : "media-playback-start"
            enabled: playerBridge.canControl
            onTriggered: playerBridge.playPause()
        }
    ]

    function toggleStyle() {
        Plasmoid.configuration.style = (root.style === "split") ? "wash" : "split";
    }

    // 旧配置里可能没有新键，统一兜底并夹到设置页允许的范围
    function clampInt(value, fallback, min, max) {
        const n = Number(value);
        if (!isFinite(n))
            return fallback;
        return Math.max(min, Math.min(max, Math.round(n)));
    }

    compactRepresentation: CompactCard {
        bridge: playerBridge
        uiPalette: root.uiPalette
        showCover: root.panelShowCover
        showTitle: root.panelShowTitle
        showPrevNext: root.panelShowPrevNext
        showProgress: root.panelShowProgress
        showBackground: root.panelShowBackground
        autoLayout: root.panelAutoLayout
        preferredBarWidth: root.panelWidth
        fontPixelSize: root.panelFontAuto ? 0 : root.panelFontSize
        coverPixelSize: root.panelCoverSize
        buttonPixelSize: root.panelButtonSize
        edgePadding: root.panelPadding
        coverGapPx: root.panelCoverGap
        titleGapPx: root.panelTitleGap
        buttonGapPx: root.panelButtonGap
    }

    fullRepresentation: Item {
        id: full
        implicitWidth: root.desktopWidth
        implicitHeight: root.desktopHeight
        Layout.minimumWidth: 300
        Layout.minimumHeight: 150
        Layout.preferredWidth: root.desktopWidth
        Layout.preferredHeight: root.desktopHeight

        Loader {
            anchors.fill: parent
            sourceComponent: root.style === "split" ? splitComponent : washComponent
        }
        Component {
            id: washComponent
            WashCard {
                bridge: playerBridge
                uiPalette: root.uiPalette
                showAlbum: root.showAlbum
                showVolume: root.showVolume
                baseFontSize: root.desktopFontSize
            }
        }
        Component {
            id: splitComponent
            SplitCard {
                bridge: playerBridge
                uiPalette: root.uiPalette
                showAlbum: root.showAlbum
                showVolume: root.showVolume
                baseFontSize: root.desktopFontSize
            }
        }

        // 滚轮调音量（跨播放器统一走 KMPRIS，会带 Plasma 音量 OSD）
        WheelHandler {
            onWheel: (event) => {
                if (event.angleDelta.y !== 0) {
                    playerBridge.changeVolume(event.angleDelta.y > 0 ? 0.05 : -0.05);
                }
            }
        }
        // 双击卡片空白处播放/暂停
        TapHandler {
            acceptedButtons: Qt.LeftButton
            onDoubleTapped: playerBridge.playPause()
        }
    }
}
