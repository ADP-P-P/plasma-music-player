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
    property bool cfg_showAlbum: true
    property bool cfg_showVolume: true
    property int cfg_desktopFontSize: 16
    property int cfg_desktopWidth: 360
    property int cfg_desktopHeight: 180
    // 对话框还会写这些用于"默认值"按钮
    property string cfg_styleDefault: "wash"
    property bool cfg_showAlbumDefault: true
    property bool cfg_showVolumeDefault: true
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
                currentIndex: page.cfg_style === "split" ? 1 : 0
                onActivated: page.cfg_style = (currentIndex === 1) ? "split" : "wash"
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: i18n("Display")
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
