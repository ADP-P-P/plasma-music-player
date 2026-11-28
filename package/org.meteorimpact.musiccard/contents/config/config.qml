import QtQuick

import org.kde.plasma.configuration

// 设置对话框分两页：顶栏只影响面板紧凑条，桌面只影响完整卡片
ConfigModel {
    ConfigCategory {
        name: i18n("Panel")
        icon: "preferences-system-windows"
        source: "configPanel.qml"
    }
    ConfigCategory {
        name: i18n("Desktop")
        icon: "preferences-desktop-theme"
        source: "configDesktop.qml"
    }
}