import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    // Plasma 配置对话框会读写这些 cfg_* 属性，名字要和 main.xml 里的 entry 对应
    property string cfg_style: "wash"
    property bool cfg_showAlbum: true
    property bool cfg_showVolume: true
    // 对话框还会写这两个用于"默认值"按钮
    property string cfg_styleDefault: "wash"
    property bool cfg_showAlbumDefault: true
    property bool cfg_showVolumeDefault: true

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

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
        }

        Item { Layout.fillHeight: true }
    }
}
