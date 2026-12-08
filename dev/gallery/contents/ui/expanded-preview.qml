import QtQuick
import org.kde.plasma.private.mpris as Mpris
import "cards" as Cards

// 顶栏展开大卡片的离屏预览：深/浅、两套外观、多音源指示器、空闲态和最小尺寸。
Item {
    id: gallery
    width: 1240
    height: 1240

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

    Text { x: 40; y: 18; text: "Music Card · 展开大卡片"; color: "#e9eaef"; font.pixelSize: 15; font.weight: Font.DemiBold }
    Text {
        x: 40; y: 40
        text: bridge.hasPlayer ? (bridge.track + " — " + bridge.artist) : "当前没有 MPRIS 播放器"
        color: "#7d8492"; font.pixelSize: 11
    }

    Text { x: 40; y: 68; text: "A · 封面晕染 · 420×240"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 86; width: 420; height: 240
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 500; y: 68; text: "C · 封面切块 · 420×240"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.SplitCard {
        x: 500; y: 86; width: 420; height: 240
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Rectangle { x: 20; y: 354; width: 1200; height: 300; radius: 16; color: "#eef0f4" }
    Text { x: 40; y: 368; text: "A · 封面晕染 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 386; width: 420; height: 240
        bridge: gallery.bridge; uiPalette: gallery.lightPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 500; y: 368; text: "C · 封面切块 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.SplitCard {
        x: 500; y: 386; width: 420; height: 240
        bridge: gallery.bridge; uiPalette: gallery.lightPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 40; y: 682; text: "空闲态 · 没有播放器"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 700; width: 420; height: 240
        bridge: null; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }
    Cards.SplitCard {
        x: 500; y: 700; width: 420; height: 240
        bridge: null; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 40; y: 972; text: "最小尺寸 360×220 · 字号 22（检查溢出）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 990; width: 360; height: 220
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 22; showAlbum: true; showVolume: true
    }
    Cards.SplitCard {
        x: 440; y: 990; width: 360; height: 220
        bridge: gallery.bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 22; showAlbum: true; showVolume: true
    }

    Text {
        x: 40; y: 1218
        text: "展开卡片默认 420×240，字号 20，圆角 18px（0–36px 可调），应用胶囊可独立开关。"
        color: "#5f6672"; font.pixelSize: 11
    }
}
