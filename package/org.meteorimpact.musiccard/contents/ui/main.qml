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
    readonly property bool showAppBadge: Plasmoid.configuration.showAppBadge !== false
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

    // 桌面卡片独立设置：圆角、字号和默认尺寸，和顶栏互不影响
    readonly property int desktopRadius: root.clampInt(Plasmoid.configuration.desktopRadius, 18, 0, 36)
    readonly property int desktopFontSize: root.clampInt(Plasmoid.configuration.desktopFontSize, 16, 12, 20)
    readonly property int desktopWidth: root.clampInt(Plasmoid.configuration.desktopWidth, 360, 300, 600)
    readonly property int desktopHeight: root.clampInt(Plasmoid.configuration.desktopHeight, 180, 150, 360)

    // 顶栏点击展开的大卡片：外观、圆角、显示项、字号和尺寸都是独立设置。
    // inPanel 用 formFactor 判断：面板里是 Horizontal/Vertical，桌面是 Planar。
    readonly property bool inPanel: Plasmoid.formFactor !== PlasmaCore.Types.Planar
    readonly property bool panelClickOpens: Plasmoid.configuration.panelClickOpens !== false
    readonly property string expandedStyle: Plasmoid.configuration.expandedStyle === "split" ? "split" : "wash"
    readonly property int expandedRadius: root.clampInt(Plasmoid.configuration.expandedRadius, 18, 0, 36)
    readonly property bool expandedShowAppBadge: Plasmoid.configuration.expandedShowAppBadge !== false
    readonly property bool expandedShowAlbum: Plasmoid.configuration.expandedShowAlbum !== false
    readonly property bool expandedShowVolume: Plasmoid.configuration.expandedShowVolume !== false
    readonly property int expandedFontSize: root.clampInt(Plasmoid.configuration.expandedFontSize, 20, 16, 22)
    readonly property int expandedWidth: root.clampInt(Plasmoid.configuration.expandedWidth, 420, 360, 520)
    readonly property int expandedHeight: root.clampInt(Plasmoid.configuration.expandedHeight, 240, 220, 340)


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
        rootItem: root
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
        clickOpens: root.panelClickOpens
        // 启动时 Plasmoid.expanded 可能尚未初始化，明确转成 bool，
        // 避免 “Unable to assign [undefined] to bool” 警告。
        expanded: Plasmoid.expanded === true
        onExpandRequested: function(open) {
            Plasmoid.expanded = open;
        }
    }

    fullRepresentation: Item {
        id: full
        // 面板里 fullRepresentation 是弹出层内容，桌面里它就是桌面卡片；
        // 两者的默认尺寸和最小/最大值分开设置。
        implicitWidth: root.inPanel ? root.expandedWidth : root.desktopWidth
        implicitHeight: root.inPanel ? root.expandedHeight : root.desktopHeight
        Layout.minimumWidth: root.inPanel ? 360 : 300
        Layout.minimumHeight: root.inPanel ? 220 : 150
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight
        Layout.maximumWidth: root.inPanel ? 520 : Infinity
        Layout.maximumHeight: root.inPanel ? 340 : Infinity

        Keys.enabled: root.inPanel
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Space) {
                playerBridge.playPause();
                event.accepted = true;
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
                if (!playerBridge.canSeek) {
                    return;
                }
                const delta = event.key === Qt.Key_Left ? -5 : 5;
                playerBridge.commitSeek(playerBridge.positionSec + delta);
                event.accepted = true;
            }
        }

        Loader {
            anchors.fill: parent
            sourceComponent: root.inPanel
                ? expandedComponent
                : (root.style === "split" ? splitComponent : washComponent)
        }
        Component {
            id: expandedComponent
            ExpandedCard {
                bridge: playerBridge
                uiPalette: root.uiPalette
                style: root.expandedStyle
                cardRadius: root.expandedRadius
                showAppBadge: root.expandedShowAppBadge
                showAlbum: root.expandedShowAlbum
                showVolume: root.expandedShowVolume
                baseFontSize: root.expandedFontSize
            }
        }
        Component {
            id: washComponent
            WashCard {
                bridge: playerBridge
                uiPalette: root.uiPalette
                cardRadius: root.desktopRadius
                showAppBadge: root.showAppBadge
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
                cardRadius: root.desktopRadius
                showAppBadge: root.showAppBadge
                showAlbum: root.showAlbum
                showVolume: root.showVolume
                baseFontSize: root.desktopFontSize
            }
        }

        // 双击卡片空白处播放/暂停（滚轮已由卡片切换聚焦应用、音量区单独调整音量）
        TapHandler {
            acceptedButtons: Qt.LeftButton
            onDoubleTapped: playerBridge.playPause()
        }
    }
}
