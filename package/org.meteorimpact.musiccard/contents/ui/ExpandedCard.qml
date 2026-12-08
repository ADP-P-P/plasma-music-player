import QtQuick

// 顶栏点击展开的大卡片。外观仍复用 WashCard / SplitCard，
// 只是通过 expanded 参数使用更大的封面、字号与控制键；
// 尺寸、外观、圆角、应用胶囊、专辑/音量、字号全部来自独立的 expanded* 配置。
Item {
    id: expandedCard
    property var bridge
    property var uiPalette
    property string style: "wash"
    property int cardRadius: 18
    property bool showAppBadge: true
    property bool showAlbum: true
    property bool showVolume: true
    property int baseFontSize: 20

    Loader {
        anchors.fill: parent
        sourceComponent: expandedCard.style === "split" ? splitComponent : washComponent
    }

    Component {
        id: washComponent
        WashCard {
            bridge: expandedCard.bridge
            uiPalette: expandedCard.uiPalette
            cardRadius: expandedCard.cardRadius
            showAppBadge: expandedCard.showAppBadge
            showAlbum: expandedCard.showAlbum
            showVolume: expandedCard.showVolume
            baseFontSize: expandedCard.baseFontSize
            expanded: true
        }
    }

    Component {
        id: splitComponent
        SplitCard {
            bridge: expandedCard.bridge
            uiPalette: expandedCard.uiPalette
            cardRadius: expandedCard.cardRadius
            showAppBadge: expandedCard.showAppBadge
            showAlbum: expandedCard.showAlbum
            showVolume: expandedCard.showVolume
            baseFontSize: expandedCard.baseFontSize
            expanded: true
        }
    }
}
