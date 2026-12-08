import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

// 桌面外观设置页：只有桌面上的完整卡片会用到这些选项
KCM.SimpleKCM {
    id: page

    // Plasma 配置对话框会读写这些 cfg_* 属性，名字要和 main.xml 里的 entry 对应
    property string cfg_style: "wash"
    property int cfg_desktopRadius: 18
    property bool cfg_showAppBadge: true
    property bool cfg_showAlbum: true
    property bool cfg_showVolume: true
    property int cfg_desktopFontSize: 16
    property int cfg_desktopWidth: 360
    property int cfg_desktopHeight: 180
    // 对话框还会写这些用于"默认值"按钮
    property string cfg_styleDefault: "wash"
    property int cfg_desktopRadiusDefault: 18
    property bool cfg_showAppBadgeDefault: true
    property bool cfg_showAlbumDefault: true
    property bool cfg_showVolumeDefault: true
    property int cfg_desktopFontSizeDefault: 16
    property int cfg_desktopWidthDefault: 360
    property int cfg_desktopHeightDefault: 180

    // 配置对话框会把所有 cfg_* 键作为 initialProperties 传给当前页；
    // 补齐另外两页的键，避免 “SimpleKCM does not have a property” 警告。
    // 这些属性只用于接收/回写配置，不在本页显示。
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
    property string cfg_expandedStyle: "wash"
    property int cfg_expandedRadius: 18
    property bool cfg_expandedShowAppBadge: true
    property bool cfg_expandedShowAlbum: true
    property bool cfg_expandedShowVolume: true
    property int cfg_expandedFontSize: 20
    property int cfg_expandedWidth: 420
    property int cfg_expandedHeight: 240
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

            QQC2.ComboBox {
                id: styleCombo
                Kirigami.FormData.label: i18n("Appearance")
                Layout.preferredWidth: 220
                model: [i18n("Cover wash (A)"), i18n("Cover split (C)")]
                currentIndex: page.cfg_style === "split" ? 1 : 0
                onActivated: page.cfg_style = (currentIndex === 1) ? "split" : "wash"
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Corner radius")
                from: 0
                to: 36
                stepSize: 1
                editable: false
                value: page.cfg_desktopRadius
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_desktopRadius = value
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18n("Display")
                text: i18n("App name badge")
                checked: page.cfg_showAppBadge
                onToggled: page.cfg_showAppBadge = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Album")
                checked: page.cfg_showAlbum
                onToggled: page.cfg_showAlbum = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Volume control")
                checked: page.cfg_showVolume
                onToggled: page.cfg_showVolume = checked
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Text")
                font.weight: Font.DemiBold
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Title font size")
                from: 12
                to: 20
                stepSize: 1
                editable: false
                value: page.cfg_desktopFontSize
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_desktopFontSize = value
            }

            QQC2.Label {
                Kirigami.FormData.isSection: true
                text: i18n("Card size")
                font.weight: Font.DemiBold
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Card width")
                from: 300
                to: 600
                stepSize: 10
                editable: false
                value: page.cfg_desktopWidth
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_desktopWidth = value
            }

            QQC2.SpinBox {
                Kirigami.FormData.label: i18n("Card height")
                from: 150
                to: 360
                stepSize: 10
                editable: false
                value: page.cfg_desktopHeight
                textFromValue: function (value) { return value + " px"; }
                onValueModified: page.cfg_desktopHeight = value
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18n("The title font size also adjusts the artist, album and time text. Card size sets the default size; you can still resize the card by dragging.")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        Item { Layout.fillHeight: true }
    }
}
