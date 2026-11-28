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

    compactRepresentation: CompactCard {
        bridge: playerBridge
        uiPalette: root.uiPalette
        showCover: root.panelShowCover
        showTitle: root.panelShowTitle
        showPrevNext: root.panelShowPrevNext
        showProgress: root.panelShowProgress
        showBackground: root.panelShowBackground
    }

    fullRepresentation: Item {
        id: full
        implicitWidth: 360
        implicitHeight: 180
        Layout.minimumWidth: 300
        Layout.minimumHeight: 150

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
            }
        }
        Component {
            id: splitComponent
            SplitCard {
                bridge: playerBridge
                uiPalette: root.uiPalette
                showAlbum: root.showAlbum
                showVolume: root.showVolume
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
