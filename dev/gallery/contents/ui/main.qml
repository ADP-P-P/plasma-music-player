import QtQuick
import "cards" as Cards

// 离屏预览台：同一套组件渲染深浅两套配色 + 播放/空闲两种状态，不参与正式包。
Item {
    id: gallery
    width: 1240
    height: 1010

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

    Text { x: 40; y: 18; text: "Music Card · 外观对照"; color: "#e9eaef"; font.pixelSize: 15; font.weight: Font.DemiBold }
    Text {
        x: 40; y: 40
        text: bridge.hasPlayer ? (bridge.track + " — " + bridge.artist) : "当前没有 MPRIS 播放器"
        color: "#7d8492"; font.pixelSize: 11
    }

    Text { x: 40; y: 74; text: "A · 封面晕染 · 深色"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 92; width: 360; height: 180; bridge: bridge; uiPalette: gallery.darkPalette }

    Text { x: 440; y: 74; text: "C · 封面切块 · 深色"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.SplitCard { x: 440; y: 92; width: 360; height: 180; bridge: bridge; uiPalette: gallery.darkPalette }

    Rectangle { x: 20; y: 292; width: 800; height: 232; radius: 16; color: "#eef0f4" }
    Text { x: 40; y: 306; text: "A · 封面晕染 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 324; width: 360; height: 180; bridge: bridge; uiPalette: gallery.lightPalette }

    Text { x: 440; y: 306; text: "C · 封面切块 · 浅色"; color: "#5d6470"; font.pixelSize: 10 }
    Cards.SplitCard { x: 440; y: 324; width: 360; height: 180; bridge: bridge; uiPalette: gallery.lightPalette }

    Text { x: 40; y: 548; text: "空闲态（无播放器）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.WashCard { x: 40; y: 566; width: 360; height: 180; bridge: null; uiPalette: gallery.darkPalette }
    Cards.SplitCard { x: 440; y: 566; width: 360; height: 180; bridge: null; uiPalette: gallery.darkPalette }

    Text { x: 40; y: 776; text: "面板紧凑条（深 / 浅）"; color: "#7d8492"; font.pixelSize: 10 }
    Cards.CompactCard { x: 40; y: 796; width: 246; height: 40; bridge: bridge; uiPalette: gallery.darkPalette }
    Rectangle { x: 300; y: 788; width: 266; height: 56; radius: 12; color: "#eef0f4" }
    Cards.CompactCard { x: 310; y: 796; width: 246; height: 40; bridge: bridge; uiPalette: gallery.lightPalette }

    Text {
        x: 40; y: 872
        text: "实际尺寸：桌面卡片 360×180（最小 300×150）· 面板紧凑条 246×40。"
        color: "#5f6672"; font.pixelSize: 11
    }
}
