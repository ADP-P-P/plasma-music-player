import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

// 顶栏点击展开的大卡片设置页：只影响展开卡片，不改顶栏紧凑条或桌面卡片。
KCM.SimpleKCM {
    id: page

    // 名字对应 main.xml 里的 entry；默认值同时写进 *Default，供「默认」按钮使用。
    property string cfg_expandedStyle: "wash"
    property int cfg_expandedRadius: 18
    property bool cfg_expandedShowAppBadge: true
    property bool cfg_expandedShowAlbum: true
    property bool cfg_expandedShowVolume: true
    property int cfg_expandedFontSize: 20
    property int cfg_expandedWidth: 420
    property int cfg_expandedHeight: 240

    property string cfg_expandedStyleDefault: "wash"
    property int cfg_expandedRadiusDefault: 18
    property bool cfg_expandedShowAppBadgeDefault: true
    property bool cfg_expandedShowAlbumDefault: true
    property bool cfg_expandedShowVolumeDefault: true
    property int cfg_expandedFontSizeDefault: 20
    property int cfg_expandedWidthDefault: 420
    property int cfg_expandedHeightDefault: 240

    // 配置对话框会把所有 cfg_* 键作为 initialProperties 传给当前页；
    // 补齐另外两页的键，避免 “SimpleKCM does not have a property” 警告。
    // 这些属性只用于接收/回写配置，不在本页显示。
    property string cfg_style: "wash"
    property int cfg_desktopRadius: 18
    property bool cfg_showAppBadge: true
    property bool cfg_showAlbum: true
    property bool cfg_showVolume: true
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
    property int cfg_desktopFontSize: 16
    property int cfg_desktopWidth: 360
    property int cfg_desktopHeight: 180
    property string cfg_styleDefault: "wash"
    property int cfg_desktopRadiusDefault: 18
    property bool cfg_showAppBadgeDefault: true
    property bool cfg_showAlbumDefault: true
    property bool cfg_showVolumeDefault: true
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
    property int cfg_desktopFontSizeDefault: 16
    property int cfg_desktopWidthDefault: 360
    property int cfg_desktopHeightDefault: 180

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.ComboBox {
                id: styleCombo
                Kirigami.FormData.label: i18n("Appearance")
                Layout.preferredWidth: 220
                model: [i18n("Cover wash (A)"), i18n("Cover split (C)")]
                currentIndex: page.cfg_expandedStyle === "split" ? 1 : 0
                onActivated: page.cfg_expandedStyle = (currentIndex === 1) ? "split" : "wash"
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Corner radius")
                from: 0
                to: 36
                stepSize: 1
                editable: false
                value: page.cfg_expandedRadius
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_expandedRadius = value
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18n("Display")
                text: i18n("App name badge")
                checked: page.cfg_expandedShowAppBadge
                onToggled: page.cfg_expandedShowAppBadge = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Album")
                checked: page.cfg_expandedShowAlbum
                onToggled: page.cfg_expandedShowAlbum = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Volume control")
                checked: page.cfg_expandedShowVolume
                onToggled: page.cfg_expandedShowVolume = checked
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Text")
                font.weight: Font.DemiBold
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Title font size")
                from: 16
                to: 22
                stepSize: 1
                editable: false
                value: page.cfg_expandedFontSize
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_expandedFontSize = value
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Card size")
                font.weight: Font.DemiBold
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Card width")
                from: 360
                to: 520
                stepSize: 10
                editable: false
                value: page.cfg_expandedWidth
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_expandedWidth = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Card height")
                from: 220
                to: 340
                stepSize: 10
                editable: false
                value: page.cfg_expandedHeight
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_expandedHeight = value
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18n("These settings only affect the large card opened from the panel; the panel strip and the desktop card keep their own settings.")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        Item { Layout.fillHeight: true }
    }
}