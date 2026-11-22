import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PlasmaComponents3

KCM.SimpleKCM {
    id: page

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 0

        Kirigami.FormLayout {
            Layout.fillWidth: true

            PlasmaComponents3.ComboBox {
                id: styleCombo
                Kirigami.FormData.label: "外观"
                model: ["封面晕染（A）", "封面切块（C）"]
                currentIndex: Plasmoid.configuration.style === "split" ? 1 : 0
                onActivated: {
                    Plasmoid.configuration.style = (currentIndex === 1) ? "split" : "wash";
                }
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: "显示"
                text: "专辑名"
                checked: Plasmoid.configuration.showAlbum !== false
                onToggled: Plasmoid.configuration.showAlbum = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: "音量控制"
                checked: Plasmoid.configuration.showVolume !== false
                onToggled: Plasmoid.configuration.showVolume = checked
            }
        }

        Item { Layout.fillHeight: true }
    }
}
