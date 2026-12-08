import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

// 顶栏（面板）设置页：只影响面板里的紧凑条，不影响桌面卡片
KCM.SimpleKCM {
    id: page

    // 名字对应 main.xml 里的 entry；默认值同时写进 *Default，供「默认」按钮使用
    property bool cfg_panelShowCover: true
    property bool cfg_panelShowTitle: true
    property bool cfg_panelShowPrevNext: true
    property bool cfg_panelShowProgress: true
    property bool cfg_panelShowBackground: true
    property bool cfg_panelClickOpens: true
    property int cfg_panelWidth: 240
    property bool cfg_panelAutoLayout: true
    property bool cfg_panelFontAuto: true
    property int cfg_panelFontSize: 13
    property int cfg_panelCoverSize: 28
    property int cfg_panelButtonSize: 27
    property int cfg_panelPadding: 6
    property int cfg_panelCoverGap: 7
    property int cfg_panelTitleGap: 7
    property int cfg_panelButtonGap: 7

    property bool cfg_panelShowCoverDefault: true
    property bool cfg_panelShowTitleDefault: true
    property bool cfg_panelShowPrevNextDefault: true
    property bool cfg_panelShowProgressDefault: true
    property bool cfg_panelShowBackgroundDefault: true
    property bool cfg_panelClickOpensDefault: true
    property int cfg_panelWidthDefault: 240
    property bool cfg_panelAutoLayoutDefault: true
    property bool cfg_panelFontAutoDefault: true
    property int cfg_panelFontSizeDefault: 13
    property int cfg_panelCoverSizeDefault: 28
    property int cfg_panelButtonSizeDefault: 27
    property int cfg_panelPaddingDefault: 6
    property int cfg_panelCoverGapDefault: 7
    property int cfg_panelTitleGapDefault: 7
    property int cfg_panelButtonGapDefault: 7

    // 配置对话框会把所有 cfg_* 键作为 initialProperties 传给当前页；
    // 补齐另外两页的键，避免 “SimpleKCM does not have a property” 警告。
    // 这些属性只用于接收/回写配置，不在本页显示。
    property string cfg_style: "wash"
    property int cfg_desktopRadius: 18
    property bool cfg_showAppBadge: true
    property bool cfg_showAlbum: true
    property bool cfg_showVolume: true
    property int cfg_desktopFontSize: 16
    property int cfg_desktopWidth: 360
    property int cfg_desktopHeight: 180
    property string cfg_expandedStyle: "wash"
    property int cfg_expandedRadius: 18
    property bool cfg_expandedShowAppBadge: true
    property bool cfg_expandedShowAlbum: true
    property bool cfg_expandedShowVolume: true
    property int cfg_expandedFontSize: 20
    property int cfg_expandedWidth: 420
    property int cfg_expandedHeight: 240
    property string cfg_styleDefault: "wash"
    property int cfg_desktopRadiusDefault: 18
    property bool cfg_showAppBadgeDefault: true
    property bool cfg_showAlbumDefault: true
    property bool cfg_showVolumeDefault: true
    property int cfg_desktopFontSizeDefault: 16
    property int cfg_desktopWidthDefault: 360
    property int cfg_desktopHeightDefault: 180
    property string cfg_expandedStyleDefault: "wash"
    property int cfg_expandedRadiusDefault: 18
    property bool cfg_expandedShowAppBadgeDefault: true
    property bool cfg_expandedShowAlbumDefault: true
    property bool cfg_expandedShowVolumeDefault: true
    property int cfg_expandedFontSizeDefault: 20
    property int cfg_expandedWidthDefault: 420
    property int cfg_expandedHeightDefault: 240

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Display")
                font.weight: Font.DemiBold
            }

            QQC2.CheckBox {
                text: i18n("Album cover")
                checked: page.cfg_panelShowCover
                onToggled: page.cfg_panelShowCover = checked
            }

            QQC2.CheckBox {
                text: i18n("Track title")
                checked: page.cfg_panelShowTitle
                onToggled: page.cfg_panelShowTitle = checked
            }

            QQC2.CheckBox {
                text: i18n("Previous / next buttons")
                checked: page.cfg_panelShowPrevNext
                onToggled: page.cfg_panelShowPrevNext = checked
            }

            QQC2.CheckBox {
                text: i18n("Progress line")
                checked: page.cfg_panelShowProgress
                onToggled: page.cfg_panelShowProgress = checked
            }

            QQC2.CheckBox {
                text: i18n("Rounded background")
                checked: page.cfg_panelShowBackground
                onToggled: page.cfg_panelShowBackground = checked
            }

            QQC2.CheckBox {
                text: i18n("Click to open large card")
                checked: page.cfg_panelClickOpens
                onToggled: page.cfg_panelClickOpens = checked
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Text")
                font.weight: Font.DemiBold
            }

            QQC2.CheckBox {
                text: i18n("Follow panel height")
                checked: page.cfg_panelFontAuto
                onToggled: page.cfg_panelFontAuto = checked
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Font size")
                from: 10
                to: 24
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelFontAuto
                value: page.cfg_panelFontSize
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelFontSize = value
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Layout")
                font.weight: Font.DemiBold
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Widget width")
                from: 120
                to: 400
                stepSize: 5
                editable: false
                value: page.cfg_panelWidth
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelWidth = value
            }

            QQC2.CheckBox {
                text: i18n("Auto layout (follow panel height)")
                checked: page.cfg_panelAutoLayout
                onToggled: page.cfg_panelAutoLayout = checked
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Cover size")
                from: 16
                to: 40
                stepSize: 2
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelCoverSize
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelCoverSize = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Button size")
                from: 16
                to: 36
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelButtonSize
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelButtonSize = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Padding")
                from: 2
                to: 12
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelPadding
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelPadding = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Cover–title gap")
                from: 0
                to: 16
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelCoverGap
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelCoverGap = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Title–controls gap")
                from: 0
                to: 16
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelTitleGap
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelTitleGap = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Button gap")
                from: 0
                to: 12
                stepSize: 1
                editable: false
                enabled: !page.cfg_panelAutoLayout
                value: page.cfg_panelButtonGap
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_panelButtonGap = value
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18n("The strip never overlaps neighbouring widgets: narrow panels hide the title and previous/next buttons first, and every size is capped by the panel height.")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        Item { Layout.fillHeight: true }
    }
}
