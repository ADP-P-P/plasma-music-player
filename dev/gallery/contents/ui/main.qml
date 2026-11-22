import QtQuick
import "cards" as Cards

// 预览台：只用来看两种外观在深浅配色、播放/空闲状态下的样子。
// 不安装成部件，也不参与正式包。
Item {
    id: gallery
    width: 1240
    height: 840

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

    function labelColor() { return "#7d8492" }

    Text {
        x: 40; y: 18
        text: "Music Card · 预览台"
        color: "#e9eaef"; font.pixelSize: 15; font.weight: Font.DemiBold
    }
    Text {
        x: 40; y: 40
        text: bridge.hasPlayer ? (bridge.track + " — " + bridge.artist) : "当前没有 MPRIS 播放器"
        color: "#7d8492"; font.pixelSize: 11
    }

    Text { x: 40; y: 72; text: "深色配色 · 播放中"; color: gallery.labelColor(); font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 92; width: 360; height: 180
        bridge: bridge; palette: gallery.darkPalette
    }
    Cards.SplitCard {
        x: 440; y: 92; width: 360; height: 180
        bridge: bridge; palette: gallery.darkPalette
    }
    Text { x: 440; y: 72; text: "深色配色 · 封面切块"; color: gallery.labelColor(); font.pixelSize: 10 }
    Text { x: 40; y: 290; text: "封面晕染（A）"; color: gallery.labelColor(); font.pixelSize: 10 }
    Text { x: 440; y: 290; text: "封面切块（C）"; color: gallery.labelColor(); font.pixelSize: 10 }

    Text { x: 40; y: 330; text: "浅色配色 · 播放中"; color: gallery.labelColor(); font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 350; width: 360; height: 180
        bridge: bridge; palette: gallery.lightPalette
    }
    Text { x: 440; y: 330; text: "浅色配色 · 播放中"; color: gallery.labelColor(); font.pixelSize: 10 }
    Cards.SplitCard {
        x: 440; y: 350; width: 360; height: 180
        bridge: bridge; palette: gallery.lightPalette
    }

    Text { x: 40; y: 570; text: "空闲态（无播放器）"; color: gallery.labelColor(); font.pixelSize: 10 }
    Cards.WashCard {
        x: 40; y: 590; width: 360; height: 180
        bridge: null; palette: gallery.darkPalette
    }
    Cards.SplitCard {
        x: 440; y: 590; width: 360; height: 180
        bridge: null; palette: gallery.darkPalette
    }

    Text { x: 40; y: 798; text: "面板紧凑条"; color: gallery.labelColor(); font.pixelSize: 10 }
    Cards.CompactCard {
        x: 40; y: 816; width: 246; height: 40
        bridge: bridge; palette: gallery.darkPalette
    }
    Cards.CompactCard {
        x: 310; y: 816; width: 246; height: 40
        bridge: bridge; palette: gallery.lightPalette
    }
}
