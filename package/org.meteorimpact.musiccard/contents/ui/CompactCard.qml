import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import "ColorUtils.js" as ColorUtils

// 面板紧凑条：宽高自适应。
// 宽度够时是「封面 + 歌名 + 上一首/播放/下一首」；
// 变窄时依次收起上一首/下一首、歌名，最窄只剩封面，绝不画到相邻控件上。
MouseArea {
    id: compact
    property var bridge
    property var uiPalette

    // 顶栏设置页的开关，由 main.qml 传入；gallery 里默认全开
    property bool showCover: true
    property bool showTitle: true
    property bool showPrevNext: true
    property bool showProgress: true
    property bool showBackground: true

    // 尺寸设置：autoLayout 打开时按面板高度自动推导，保持原来的自适应行为；
    // 关掉后使用下面这组像素值，并仍会按可用高度收紧，避免画出边界。
    property bool autoLayout: true
    property int preferredBarWidth: 240
    property int fontPixelSize: 0       // 0 = 跟随面板高度
    property int coverPixelSize: 28
    property int buttonPixelSize: 27
    property int edgePadding: 6
    property int coverGapPx: 7
    property int titleGapPx: 7
    property int buttonGapPx: 7

    // 顶栏点击展开：根节点自己就是 MouseArea（和 kde-awaker 的紧凑表示一致），
    // 子按钮的 MouseArea 会更早接住自己的点击，空白/封面/歌名才会落到这里。
    property var rootItem
    property bool clickOpens: true
    property bool expanded: false
    property bool wasExpanded: false
    signal expandRequested(bool open)

    acceptedButtons: Qt.LeftButton
    hoverEnabled: true
    cursorShape: compact.clickOpens ? Qt.PointingHandCursor : Qt.ArrowCursor

    onPressed: compact.wasExpanded = compact.expanded
    onClicked: {
        if (!compact.clickOpens) {
            return;
        }
        const open = !compact.wasExpanded;
        // 面板里直接操作 PlasmoidItem.expanded，和 kde-awaker 的紧凑表示一致；
        // gallery 里没有 rootItem，就退回信号，方便离屏测试。
        if (compact.rootItem) {
            compact.rootItem.expanded = open;
        } else {
            compact.expandRequested(open);
        }
    }

    // 把这组 Layout 尺寸提示交给 Plasma 面板。
    // 没有它们时面板会把紧凑条当成和面板等高的小方块（之前顶栏里只有 43×43），
    // 内容就会溢出到相邻的应用菜单上。
    Layout.minimumWidth: 96
    Layout.minimumHeight: 20
    Layout.preferredWidth: compact.preferredBarWidth
    Layout.preferredHeight: 40
    Layout.maximumWidth: 400
    Layout.maximumHeight: 64
    Layout.fillWidth: false
    Layout.fillHeight: false

    implicitWidth: compact.preferredBarWidth
    implicitHeight: 40
    clip: true

    readonly property bool dark: palette ? uiPalette.dark : ColorUtils.isDark(Kirigami.Theme.backgroundColor)
    readonly property color textColor: palette ? uiPalette.text : Kirigami.Theme.textColor
    readonly property color bgColor: palette ? uiPalette.bg : Kirigami.Theme.backgroundColor
    readonly property color faintColor: ColorUtils.alpha(textColor, 0.55)
    readonly property color hoverColor: ColorUtils.alpha(textColor, 0.12)

    readonly property bool idle: !(bridge && bridge.hasPlayer)
    readonly property bool hasArt: !idle && bridge.artUrl.length > 0
    readonly property string titleText: idle ? i18n("Nothing playing") : bridge.track

    // 自动值：所有尺寸都从实际高度推导，顶栏再矮也只是缩小，不会撑破面板
    readonly property real autoEdge: Math.max(3, Math.min(9, Math.round(height * 0.14)))
    readonly property real autoGap: Math.max(4, Math.min(8, Math.round(height * 0.17)))
    readonly property real edge: compact.autoLayout
        ? compact.autoEdge
        : Math.min(compact.edgePadding, Math.max(1, Math.floor(height * 0.22)))
    readonly property real innerHeight: Math.max(14, height - compact.edge * 2)
    readonly property real autoArtSize: Math.max(14, Math.min(32, compact.innerHeight))
    readonly property real artSize: compact.autoLayout
        ? compact.autoArtSize
        : Math.min(compact.coverPixelSize, compact.innerHeight)
    readonly property real autoTransportSize: Math.max(14, Math.min(27, compact.innerHeight))
    readonly property real transportSize: compact.autoLayout
        ? compact.autoTransportSize
        : Math.min(compact.buttonPixelSize, compact.innerHeight)
    readonly property real artRadius: Math.max(4, Math.min(8, compact.artSize * 0.24))
    readonly property real bgRadius: Math.max(4, Math.min(11, height / 2))
    readonly property real autoTitleSize: Math.max(10, Math.min(13, Math.round(height * 0.30)))
    readonly property real titleSize: compact.fontPixelSize > 0
        ? Math.max(10, Math.min(compact.fontPixelSize, Math.round(compact.innerHeight * 0.80)))
        : compact.autoTitleSize
    readonly property real artIconSize: Math.max(8, Math.round(compact.artSize * 0.46))
    readonly property real transportIconSize: Math.max(8, Math.round(compact.transportSize * 0.48))

    readonly property real gapCoverTitle: compact.autoLayout ? compact.autoGap : compact.coverGapPx
    readonly property real gapTitleControls: compact.autoLayout ? compact.autoGap : compact.titleGapPx
    readonly property real gapButtons: compact.autoLayout ? compact.autoGap : compact.buttonGapPx

    readonly property real innerWidth: Math.max(0, width - compact.edge * 2)
    readonly property bool coverVisible: compact.showCover && width >= compact.artSize + compact.edge * 2
    readonly property real coverBlock: compact.coverVisible ? compact.artSize + compact.gapCoverTitle : 0
    readonly property real titleMinRoom: Math.max(40, Math.round(compact.titleSize * 2.6))

    // 播放键至少要放得下；再窄就只剩封面（用户可点开完整卡片）
    readonly property bool controlsVisible: width >= 80 && compact.innerWidth - compact.coverBlock >= compact.transportSize
    // 上一首/下一首只在给歌名留够空间时才出现，否则先收起它们
    readonly property bool prevNextVisible: compact.controlsVisible && compact.showPrevNext
        && compact.innerWidth - compact.coverBlock
            - (3 * compact.transportSize + 2 * compact.gapButtons) - compact.gapTitleControls >= compact.titleMinRoom
    readonly property real controlsWidth: compact.controlsVisible
        ? (compact.prevNextVisible ? 3 * compact.transportSize + 2 * compact.gapButtons : compact.transportSize)
        : 0
    readonly property real titleRoom: compact.innerWidth - compact.coverBlock
        - (compact.controlsVisible ? compact.controlsWidth + compact.gapTitleControls : 0)
    readonly property bool titleVisible: compact.showTitle && compact.titleRoom >= compact.titleMinRoom
    // 歌名被挤掉、卡片又很窄时，把封面和播放键作为一组居中，避免中间空一大块
    readonly property bool centeredControls: !compact.titleVisible && width < 140
    readonly property real rowGroupWidth: (compact.coverVisible ? compact.artSize : 0)
        + (compact.coverVisible && compact.controlsVisible ? compact.gapCoverTitle : 0)
        + (compact.controlsVisible ? compact.controlsWidth : 0)

    // 底板：不显示时整张卡片透明，只留内容和进度线
    Rectangle {
        anchors.fill: parent
        radius: compact.bgRadius
        visible: compact.showBackground
        color: ColorUtils.alpha(compact.textColor, 0.07)
        border.width: 1
        border.color: ColorUtils.alpha(compact.textColor, 0.06)
    }

    Item {
        id: content
        anchors.fill: parent
        anchors.leftMargin: compact.edge
        anchors.rightMargin: compact.edge

        // 封面
        Item {
            id: cover
            width: compact.artSize
            height: compact.artSize
            visible: compact.coverVisible
            y: (content.height - height) / 2
            // 只剩封面时居中；封面+播放键的小组合也居中，否则靠左
            x: compact.centeredControls
                ? (content.width - compact.rowGroupWidth) / 2
                : (compact.titleVisible || compact.controlsVisible)
                    ? 0
                    : (content.width - width) / 2

            Rectangle {
                anchors.fill: parent
                radius: compact.artRadius
                visible: !compact.hasArt
                color: ColorUtils.alpha(compact.textColor, 0.08)
            }
            MaskedImage {
                anchors.fill: parent
                radius: Math.round(compact.artRadius)
                source: compact.hasArt ? compact.bridge.artUrl : ""
                decodeSize: Math.max(64, Math.ceil(compact.artSize * 2))
            }
            TintedIcon {
                anchors.centerIn: parent
                visible: !compact.hasArt
                source: "assets/note.svg"
                color: compact.faintColor
                iconSize: compact.artIconSize
            }
        }

        // 歌名：宽度由左右锚点算出，超长就省略号，不会被按钮盖住
        Text {
            id: title
            visible: compact.titleVisible
            anchors.left: compact.coverVisible ? cover.right : parent.left
            anchors.right: compact.controlsVisible ? controls.left : parent.right
            anchors.leftMargin: compact.coverVisible ? compact.gapCoverTitle : 0
            anchors.rightMargin: compact.controlsVisible ? compact.gapTitleControls : 0
            anchors.verticalCenter: parent.verticalCenter
            text: compact.titleText
            color: compact.idle ? compact.faintColor : compact.textColor
            font.pixelSize: compact.titleSize
            font.weight: Font.DemiBold
            maximumLineCount: 1
            elide: Text.ElideRight
            clip: true
        }

        // 播放控制：窄时只留播放键，够宽才加回上一首/下一首
        Row {
            id: controls
            spacing: compact.gapButtons
            height: compact.transportSize
            visible: compact.controlsVisible
            y: (content.height - height) / 2
            x: compact.centeredControls
                ? (compact.coverVisible
                    ? cover.x + cover.width + compact.gapCoverTitle
                    : (content.width - implicitWidth) / 2)
                : (compact.coverVisible || compact.titleVisible)
                    ? content.width - implicitWidth
                    : (content.width - implicitWidth) / 2

            IconButton {
                visible: compact.prevNextVisible
                iconSource: "assets/prev.svg"
                iconColor: compact.faintColor
                hoverColor: compact.hoverColor
                iconSize: compact.transportIconSize
                buttonSize: compact.transportSize
                tooltip: i18n("Previous")
                enabled: !!(compact.bridge && compact.bridge.canGoPrevious)
                onClicked: compact.bridge.previous()
            }
            Item {
                width: compact.transportSize
                height: compact.transportSize
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: compact.idle ? ColorUtils.alpha(compact.textColor, 0.18) : compact.textColor
                }
                TintedIcon {
                    anchors.centerIn: parent
                    source: (compact.bridge && compact.bridge.playing) ? "assets/pause.svg" : "assets/play.svg"
                    color: compact.bgColor
                    iconSize: compact.transportIconSize
                    opacity: compact.idle ? 0.5 : 1.0
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    enabled: compact.bridge && compact.bridge.canControl
                    onClicked: compact.bridge.playPause()
                }
            }
            IconButton {
                visible: compact.prevNextVisible
                iconSource: "assets/next.svg"
                iconColor: compact.faintColor
                hoverColor: compact.hoverColor
                iconSize: compact.transportIconSize
                buttonSize: compact.transportSize
                tooltip: i18n("Next")
                enabled: !!(compact.bridge && compact.bridge.canGoNext)
                onClicked: compact.bridge.next()
            }
        }

        // 控件区的空白和禁用按钮不应该落到整条展开区上：
        // 这里用一个透明的 MouseArea 吃掉这些点击，启用中的按钮仍然在它上面。
        MouseArea {
            anchors.fill: controls
            z: -1
            acceptedButtons: Qt.LeftButton
            enabled: compact.controlsVisible
        }
    }

    // 底部进度线
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        anchors.bottomMargin: 1
        height: 2
        radius: 1
        color: ColorUtils.alpha(compact.textColor, 0.13)
        visible: compact.showProgress && !compact.idle
    }
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 1
        anchors.bottomMargin: 1
        width: Math.max(0, Math.min(1, compact.bridge ? compact.bridge.progress : 0)) * Math.max(0, parent.width - 2)
        height: 2
        radius: 1
        color: compact.textColor
        visible: compact.showProgress && !compact.idle
    }

}
