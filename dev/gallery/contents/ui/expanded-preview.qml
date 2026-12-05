import QtQuick
import "cards" as Cards

// 顶栏展开大卡片的离屏预览：深/浅、两套外观、空闲态和最小尺寸。
Item {
    id: gallery
    width: 1240
    height: 1240

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#0b0c10" }
            GradientStop { position: 1.0; color: "#151821" }
        }
    }

    Cards.PlayerBridge { id: bridge }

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
        bridge: bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 500; y: 68; text: "C · 封面切块 · 420×240"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.SplitCard {
        x: 500; y: 86; width: 420; height: 240
        bridge: bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Rectangle { x: 20; y: 354; width: 1200; height: 300; radius: 16; color: "#eef0f4" }
    Text { x: 40; y: 368; text: "A · 封面晕染 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 386; width: 420; height: 240
        bridge: bridge; uiPalette: gallery.lightPalette
        expanded: true; baseFontSize: 20; showAlbum: true; showVolume: true
    }

    Text { x: 500; y: 368; text: "C · 封面切块 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.SplitCard {
        x: 500; y: 386; width: 420; height: 240
        bridge: bridge; uiPalette: gallery.lightPalette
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
        bridge: bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 22; showAlbum: true; showVolume: true
    }
    Cards.SplitCard {
        x: 440; y: 990; width: 360; height: 220
        bridge: bridge; uiPalette: gallery.darkPalette
        expanded: true; baseFontSize: 22; showAlbum: true; showVolume: true
    }

    Text {
        x: 40; y: 1218
        text: "展开卡片默认 420×240，字号 20；设置范围 360×520 / 220×340 / 16–22。桌面卡片与顶栏紧凑条保持原尺寸。"
        color: "#5f6672"; font.pixelSize: 11
    }
}