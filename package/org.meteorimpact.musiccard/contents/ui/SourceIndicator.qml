import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import "ColorUtils.js" as ColorUtils

// 封面右侧竖向多音源指示器：
// - 始终保留固定布局宽度（单音源时 opacity: 0 隐形且不响应点击，避免新增音源时右侧内容横向抖动）
// - 聚焦项为竖向长胶囊，显示当前封面动态强调色；其他项为圆点，显示归一化后的软件图标主色
// - 点击热区横向扩展到 23px 且纵向无缝衔接，配合整卡滚轮即可轻松盲切
Item {
    id: indicator
    property var bridge
    property bool dark: true
    property bool expanded: false
    property color accentColor: "#ffffff"
    property color textColor: "#ffffff"

    // 左右等距居中在封面与右侧文本区之间（展开 8+4+8=20px，桌面 7+4+7=18px），
    // 圆点高度略带 1px 直边（4×5, radius 1.8）保证与长胶囊左右边缘在抗锯齿后视觉宽度完全齐平
    readonly property int dotWidth: 4
    readonly property int sidePad: expanded ? 8 : 7
    readonly property int slotWidth: sidePad * 2 + dotWidth
    readonly property int hitWidth: 24

    implicitWidth: slotWidth
    implicitHeight: 74

    readonly property var players: (bridge && bridge.players) ? bridge.players : []
    readonly property int count: players.length
    readonly property int activeIndex: bridge ? bridge.activePlayerIndex : -1
    readonly property bool multiSource: count > 1

    readonly property int basePillHeight: expanded ? 18 : 15
    readonly property int baseDotHeight: 5
    readonly property int baseGap: expanded ? 6 : 5
    readonly property real availHeight: Math.max(24, height - 8)
    readonly property real neededHeight: count > 0
        ? basePillHeight + Math.max(0, count - 1) * (baseDotHeight + baseGap)
        : 0
    readonly property real fitScale: (neededHeight > availHeight && neededHeight > 0)
        ? (availHeight / neededHeight)
        : 1.0

    readonly property int pillHeight: Math.max(8, Math.round(basePillHeight * fitScale))
    readonly property int dotHeight: Math.max(3, Math.round(baseDotHeight * fitScale))
    readonly property int gap: Math.max(2, Math.round(baseGap * fitScale))

    // 按图标名缓存主色：{ [iconKey]: { valid: bool, color: color } }
    property var _iconColorCache: ({})
    property int _cacheRev: 0

    function _extractSwatchColor(palette, dominant) {
        if (!palette || palette.length === 0) {
            return null;
        }
        if (dominant) {
            const dhsl = ColorUtils.rgbToHsl(dominant.r, dominant.g, dominant.b);
            if (dhsl.s >= 0.14 && dhsl.l > 0.05 && dhsl.l < 0.95) {
                return dominant;
            }
        }
        let bestColor = null;
        let bestScore = 0;
        for (let i = 0; i < palette.length; ++i) {
            const sw = palette[i];
            if (!sw || !sw.color) {
                continue;
            }
            const c = sw.color;
            const hsl = ColorUtils.rgbToHsl(c.r, c.g, c.b);
            if (hsl.s < 0.12 || hsl.l < 0.05 || hsl.l > 0.95) {
                continue;
            }
            const score = hsl.s * (1 - Math.abs(hsl.l - 0.5) * 0.6);
            if (score > bestScore) {
                bestScore = score;
                bestColor = c;
            }
        }
        return bestColor;
    }

    function _storeIconColor(key, rawColor) {
        if (!key || key.length === 0) {
            return;
        }
        if (rawColor) {
            indicator._iconColorCache[key] = {
                valid: true,
                r: rawColor.r,
                g: rawColor.g,
                b: rawColor.b
            };
        } else {
            indicator._iconColorCache[key] = { valid: false };
        }
        indicator._cacheRev++;
    }

    Item {
        id: visualLayer
        anchors.fill: parent
        opacity: indicator.multiSource ? 1.0 : 0.0
        visible: opacity > 0.001
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Column {
            id: trackColumn
            anchors.centerIn: parent
            spacing: 0

            Repeater {
                model: indicator.players

                delegate: Item {
                    id: dotDelegate
                    readonly property bool isActive: index === indicator.activeIndex
                    readonly property bool isPlaying: !!(modelData && modelData.playing)
                    readonly property string appName: (modelData && modelData.identity && modelData.identity.length > 0)
                        ? modelData.identity
                        : i18n("Player")
                    readonly property string iconKey: (modelData && (modelData.iconName || modelData.desktopEntry))
                        ? String(modelData.iconName || modelData.desktopEntry)
                        : ""
                    readonly property string presetBrand: (modelData && modelData.brandColor)
                        ? String(modelData.brandColor)
                        : ""

                    readonly property int targetVisualHeight: isActive
                        ? indicator.pillHeight
                        : (hitHover.hovered ? indicator.dotHeight + 3 : indicator.dotHeight)

                    width: indicator.hitWidth
                    height: (isActive ? indicator.pillHeight : indicator.dotHeight) + indicator.gap

                    Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }

                    // 只有缓存尚未命中且没有预设颜色时才让 ImageColors 解析一次系统图标色
                    Kirigami.ImageColors {
                        id: iconColors
                        source: (dotDelegate.presetBrand.length === 0
                            && dotDelegate.iconKey.length > 0
                            && indicator._iconColorCache[dotDelegate.iconKey] === undefined)
                            ? dotDelegate.iconKey
                            : ""
                        onPaletteChanged: {
                            if (dotDelegate.iconKey.length === 0) {
                                return;
                            }
                            const c = indicator._extractSwatchColor(iconColors.palette, iconColors.dominant);
                            indicator._storeIconColor(dotDelegate.iconKey, c);
                        }
                        Component.onCompleted: {
                            if (source !== "") {
                                iconColors.update();
                            }
                        }
                    }

                    readonly property color resolvedIconColor: {
                        const _ = indicator._cacheRev;
                        if (dotDelegate.presetBrand.length > 0) {
                            return ColorUtils.accentFrom(Qt.color(dotDelegate.presetBrand), indicator.dark);
                        }
                        const cached = dotDelegate.iconKey.length > 0
                            ? indicator._iconColorCache[dotDelegate.iconKey]
                            : undefined;
                        if (cached && cached.valid) {
                            return ColorUtils.accentFrom(Qt.rgba(cached.r, cached.g, cached.b, 1), indicator.dark);
                        }
                        // 无图标或黑白图标：退回中性文字色
                        return ColorUtils.alpha(indicator.textColor, 0.72);
                    }

                    readonly property real resolvedOpacity: {
                        if (dotDelegate.isActive || hitHover.hovered) {
                            return 1.0;
                        }
                        return dotDelegate.isPlaying ? 0.82 : 0.50;
                    }

                    Rectangle {
                        x: Math.round((parent.width - width) / 2)
                        y: Math.round((parent.height - height) / 2)
                        width: indicator.dotWidth
                        height: dotDelegate.targetVisualHeight
                        radius: width / 2
                        color: dotDelegate.isActive ? indicator.accentColor : dotDelegate.resolvedIconColor
                        opacity: dotDelegate.resolvedOpacity

                        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 180 } }
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                    }

                    HoverHandler {
                        id: hitHover
                        enabled: indicator.multiSource
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: indicator.multiSource
                        cursorShape: indicator.multiSource ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: {
                            if (indicator.bridge) {
                                indicator.bridge.selectPlayer(index);
                            }
                        }
                    }

                    PlasmaComponents3.ToolTip {
                        text: dotDelegate.appName
                        visible: indicator.multiSource && hitHover.hovered && dotDelegate.appName.length > 0
                        delay: 320
                    }
                }
            }
        }
    }
}
