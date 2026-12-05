import QtQuick

import org.kde.plasma.configuration

// 设置对话框分三页：顶栏只影响紧凑条，展开卡片只影响顶栏弹出的大卡片，
// 桌面只影响桌面上的完整卡片。
ConfigModel {
    ConfigCategory {
        name: i18n("Panel")
        icon: "preferences-system-windows"
        source: "configPanel.qml"
    }
    ConfigCategory {
        name: i18n("Expanded card")
        icon: "view-fullscreen"
        source: "configExpanded.qml"
    }
    ConfigCategory {
        name: i18n("Desktop")
        icon: "preferences-desktop-theme"
        source: "configDesktop.qml"
    }
}