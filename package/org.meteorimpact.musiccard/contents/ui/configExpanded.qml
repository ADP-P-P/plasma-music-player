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
    property bool cfg_expandedShowAlbum: true
    property bool cfg_expandedShowVolume: true
    property int cfg_expandedFontSize: 20
    property int cfg_expandedWidth: 420
    property int cfg_expandedHeight: 240

    property string cfg_expandedStyleDefault: "wash"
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
                currentIndex: page.cfg_expandedStyle === "split" ? 1 : 0
                onActivated: page.cfg_expandedStyle = (currentIndex === 1) ? "split" : "wash"
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18n("Display")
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