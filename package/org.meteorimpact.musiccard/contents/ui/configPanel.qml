import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts

import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

// 顶栏（面板）设置页：只影响面板里的紧凑条，不影响桌面卡片
KCM.SimpleKCM {
    id: page

    // 名字对应 main.xml 里的 entry；全部默认开启，老配置升级后行为不变
    property bool cfg_panelShowCover: true
    property bool cfg_panelShowTitle: true
    property bool cfg_panelShowPrevNext: true
    property bool cfg_panelShowProgress: true
    property bool cfg_panelShowBackground: true
    property bool cfg_panelShowCoverDefault: true
    property bool cfg_panelShowTitleDefault: true
    property bool cfg_panelShowPrevNextDefault: true
    property bool cfg_panelShowProgressDefault: true
    property bool cfg_panelShowBackgroundDefault: true

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Kirigami.Units.largeSpacing

        Kirigami.FormLayout {
            Layout.fillWidth: true

            QQC2.CheckBox {
                Kirigami.FormData.label: i18n("Display")
                text: i18n("Album cover")
                checked: page.cfg_panelShowCover
                onToggled: page.cfg_panelShowCover = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Track title")
                checked: page.cfg_panelShowTitle
                onToggled: page.cfg_panelShowTitle = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Previous / next buttons")
                checked: page.cfg_panelShowPrevNext
                onToggled: page.cfg_panelShowPrevNext = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Progress line")
                checked: page.cfg_panelShowProgress
                onToggled: page.cfg_panelShowProgress = checked
            }

            QQC2.CheckBox {
                Kirigami.FormData.label: ""
                text: i18n("Rounded background")
                checked: page.cfg_panelShowBackground
                onToggled: page.cfg_panelShowBackground = checked
            }
        }

        QQC2.Label {
            Layout.fillWidth: true
            text: i18n("When the panel is too narrow, the track title and previous/next buttons hide automatically so nothing overlaps neighbouring widgets.")
            wrapMode: Text.WordWrap
            opacity: 0.7
        }

        Item { Layout.fillHeight: true }
    }
}