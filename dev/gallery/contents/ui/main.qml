import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "cards" as Cards

// 离屏预览台：同一套组件渲染深浅两套配色、多音源指示器、圆角/胶囊配置与自适应面板紧凑条。
Item {
    id: gallery
    width: 1240
    height: 1010

    readonly property url sampleCover1: Qt.resolvedUrl("../../../../prototype/assets/cover.jpg")
    readonly property url sampleCover2: Qt.resolvedUrl("../../../../prototype/assets/cover2.jpg")

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0b0c10" }
            GradientStop { position: 1.0; color: "#151821" }
        }
    }

    Cards.PlayerBridge { id: liveBridge }

    // 若当前会话已有 ≥2 个真实 MPRIS 音源则直接展示真实多音源；
    // 若只有 1 个或没有播放器，自动补齐示例后台音源，确保预览图能直观看到竖向多音源指示器。
    readonly property bool useLive: liveBridge.playerCount >= 2 && liveBridge.artUrl.length > 0

    Cards.PlayerBridge {
        id: demoBridge
        mockPlayers: {
            if (gallery.useLive) {
                return null;
            }
            const first = (liveBridge.hasPlayer && liveBridge.artUrl.length > 0) ? {
                identity: liveBridge.identity || "Open Orpheus",
                iconName: liveBridge.iconName || "multimedia-player",
                desktopEntry: liveBridge.desktopEntry || "multimedia-player",
                brandColor: "#e06c75",
                playbackStatus: liveBridge.playbackStatus,
                track: liveBridge.track,
                artist: liveBridge.artist,
                album: liveBridge.album,
                artUrl: liveBridge.artUrl || String(gallery.sampleCover1),
                position: liveBridge.positionSec * 1000000,
                length: liveBridge.lengthSec * 1000000,
                volume: liveBridge.volume,
                rate: 1.0,
                loopStatus: liveBridge.loopStatus,
                shuffle: liveBridge.shuffleStatus,
                canControl: true,
                canSeek: true,
                canGoNext: true,
                canGoPrevious: true,
                canRaise: true
            } : {
                identity: "Open Orpheus",
                iconName: "multimedia-player",
                desktopEntry: "multimedia-player",
                brandColor: "#e06c75",
                playbackStatus: Mpris.PlaybackStatus.Playing,
                track: "Song After Midnight (Song For Denise)",
                artist: "Bon Entendeur",
                album: "Minuit",
                artUrl: String(gallery.sampleCover1),
                position: 125 * 1000000,
                length: 185 * 1000000,
                volume: 0.72,
                rate: 1.0,
                loopStatus: Mpris.LoopStatus.None,
                shuffle: Mpris.ShuffleStatus.Off,
                canControl: true,
                canSeek: true,
                canGoNext: true,
                canGoPrevious: true,
                canRaise: true
            };
            return [
                first,
                {
                    identity: "Firefox",
                    iconName: "firefox",
                    desktopEntry: "firefox",
                    brandColor: "#ff7139",
                    playbackStatus: Mpris.PlaybackStatus.Playing,
                    track: "Night Drive · 4K HDR",
                    artist: "Bilibili",
                    album: "",
                    artUrl: String(gallery.sampleCover2),
                    position: 42 * 1000000,
                    length: 310 * 1000000,
                    volume: 0.55,
                    rate: 1.0,
                    loopStatus: Mpris.LoopStatus.None,
                    shuffle: Mpris.ShuffleStatus.Off,
                    canControl: true,
                    canSeek: true,
                    canGoNext: true,
                    canGoPrevious: true,
                    canRaise: true
                },
                {
                    identity: "Spotify",
                    iconName: "spotify",
                    desktopEntry: "spotify",
                    brandColor: "#1ed760",
                    playbackStatus: Mpris.PlaybackStatus.Paused,
                    track: "Veridis Quo",
                    artist: "Daft Punk",
                    album: "Discovery",
                    artUrl: String(gallery.sampleCover2),
                    position: 90 * 1000000,
                    length: 345 * 1000000,
                    volume: 0.80,
                    rate: 1.0,
                    loopStatus: Mpris.LoopStatus.None,
                    shuffle: Mpris.ShuffleStatus.Off,
                    canControl: true,
                    canSeek: true,
                    canGoNext: true,
                    canGoPrevious: true,
                    canRaise: true
                }
            ];
        }
    }

    readonly property var bridge: gallery.useLive ? liveBridge : demoBridge

    readonly property var darkPalette: ({ text: "#fcfcfc", bg: "#202326", highlight: "#3daee9", dark: true })
    readonly property var lightPalette: ({ text: "#1b1e23", bg: "#fcfcfd", highlight: "#3daee9", dark: false })

    Text { x: 40; y: 18; text: "Music Card · 外观对照（多音源指示器 · 应用胶囊 · 自定义圆角）"; color: "#e9eaef"; font.pixelSize: 15; font.weight: Font.DemiBold }
    Text {
        x: 40; y: 40
        text: bridge.hasPlayer ? (bridge.track + " — " + bridge.artist) : "当前没有 MPRIS 播放器"
        color: "#7d8492"; font.pixelSize: 11
    }

    Text { x: 40; y: 74; text: "A · 封面晕染 · 深色（多音源）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 92; width: 360; height: 180; bridge: gallery.bridge; uiPalette: gallery.darkPalette }

    Text { x: 440; y: 74; text: "C · 封面切块 · 深色（多音源）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.SplitCard { x: 440; y: 92; width: 360; height: 180; bridge: gallery.bridge; uiPalette: gallery.darkPalette }

    Text { x: 840; y: 74; text: "圆角 8px · 隐藏应用胶囊"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.SplitCard {
        x: 840; y: 92; width: 360; height: 180
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        cardRadius: 8; showAppBadge: false
    }

    Rectangle { x: 20; y: 292; width: 800; height: 232; radius: 16; color: "#eef0f4" }
    Text { x: 40; y: 306; text: "A · 封面晕染 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 324; width: 360; height: 180; bridge: gallery.bridge; uiPalette: gallery.lightPalette }

    Text { x: 440; y: 306; text: "C · 封面切块 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.SplitCard { x: 440; y: 324; width: 360; height: 180; bridge: gallery.bridge; uiPalette: gallery.lightPalette }

    Text { x: 840; y: 306; text: "大圆角 28px · 封面晕染"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 840; y: 324; width: 360; height: 180
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        cardRadius: 28
    }

    Text { x: 40; y: 548; text: "空闲态（无播放器）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 566; width: 360; height: 180; bridge: null; uiPalette: gallery.darkPalette }
    Cards.SplitCard { x: 440; y: 566; width: 360; height: 180; bridge: null; uiPalette: gallery.darkPalette }

    Text {
        x: 40; y: 776
        text: "面板紧凑条（240 完整 / 180 收起上一首下一首 / 120 封面+播放 / 64 仅封面）"
        color: "#7d8492"; font.pixelSize: 10
    }
    Cards.CompactCard { x: 40; y: 800; width: 240; height: 40; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Cards.CompactCard { x: 300; y: 800; width: 180; height: 40; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Cards.CompactCard { x: 500; y: 800; width: 120; height: 40; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Cards.CompactCard { x: 640; y: 800; width: 64; height: 40; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Text { x: 40; y: 846; text: "240×40 · 完整"; color: "#7d8492"; font.pixelSize: 10 }
    Text { x: 300; y: 846; text: "180×40 · 无上一首/下一首"; color: "#7d8492"; font.pixelSize: 10 }
    Text { x: 500; y: 846; text: "120×40 · 封面 + 播放"; color: "#7d8492"; font.pixelSize: 10 }
    Text { x: 640; y: 846; text: "64×40 · 仅封面"; color: "#7d8492"; font.pixelSize: 10 }

    Text { x: 40; y: 874; text: "顶栏较矮时整体缩小（深 / 浅）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.CompactCard { x: 40; y: 898; width: 240; height: 28; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Cards.CompactCard { x: 300; y: 898; width: 240; height: 20; bridge: gallery.bridge; uiPalette: gallery.darkPalette }
    Rectangle { x: 552; y: 890; width: 256; height: 56; radius: 12; color: "#eef0f4" }
    Cards.CompactCard { x: 560; y: 898; width: 240; height: 40; bridge: gallery.bridge; uiPalette: gallery.lightPalette }
    Text { x: 40; y: 950; text: "240×28"; color: "#7d8492"; font.pixelSize: 10 }
    Text { x: 300; y: 950; text: "240×20"; color: "#7d8492"; font.pixelSize: 10 }
    Text { x: 560; y: 950; text: "240×40 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }

    Text { x: 820; y: 874; text: "自定义 300×40 · 字号 16 · 间距 12"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.CompactCard {
        x: 820; y: 898; width: 300; height: 40
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        autoLayout: false; preferredBarWidth: 300; fontPixelSize: 16
        coverGapPx: 12; titleGapPx: 12; buttonGapPx: 8
    }
    Text { x: 820; y: 950; text: "300×40 · 字号 16 / 间距 12"; color: "#7d8492"; font.pixelSize: 10 }

    Text {
        x: 40; y: 982
        text: "桌面卡片默认 360×180（圆角 0–36px 可调，应用胶囊可开关）· 多音源在封面右侧显示竖向指示器，点击或滚轮切换，音量区滚轮独立调音。"
        color: "#5f6672"; font.pixelSize: 11
    }
}
