import QtQuick
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root

    pluginId: "islandTuner"

    readonly property var islandBar: {
        SettingsData.barConfigs;
        const configs = SettingsData.barConfigs || [];
        const isIslandEntry = entry => typeof entry === "string" ? entry === "island" : (entry?.id === "island" || entry?.widgetId === "island");
        const hasIslandWidget = cfg => ["leftWidgets", "centerWidgets", "rightWidgets"].some(section => (cfg?.[section] || []).some(isIslandEntry));
        return configs.find(cfg => SettingsData.isIslandBarConfig(cfg)) || configs.find(hasIslandWidget) || configs[0] || null;
    }
    readonly property real currentScale: {
        SettingsData.barConfigs;
        const bar = root.islandBar;
        if (!bar)
            return 1.0;
        const value = Number(SettingsData.islandSettings(bar)?.islandHomeFontScale ?? 1.0);
        return isNaN(value) ? 1.0 : Math.max(0.5, Math.min(2.0, value));
    }
    readonly property int scalePercent: Math.round(root.currentScale * 100)

    function applyScale(percent) {
        const bar = root.islandBar;
        const numeric = Number(percent);
        if (!bar || isNaN(numeric))
            return;
        const clamped = Math.max(50, Math.min(200, Math.round(numeric)));
        if (clamped === root.scalePercent)
            return;
        SettingsData.setIslandSettings(bar.id, {
            "islandHomeFontScale": clamped / 100
        });
    }

    StyledText {
        width: parent.width
        text: I18n.tr("灵动岛缩放")
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightMedium
        color: Theme.surfaceText
    }

    StyledText {
        width: parent.width
        text: I18n.tr("调灵动岛紧凑行的字号和图标大小，拖动即时生效并保存到灵动岛栏配置。官方 DMS 插件接口没有灵动岛这一层，缩放由自定义 shell 的岛补丁读取这个倍率完成。")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceTextSecondary
        wrapMode: Text.WordWrap
    }

    Item {
        width: parent.width
        implicitHeight: Math.max(scaleTitle.implicitHeight, percentLabel.implicitHeight)

        StyledText {
            id: scaleTitle
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            text: I18n.tr("字号与图标倍率")
            font.pixelSize: Theme.fontSizeMedium
            font.weight: Theme.fontWeightMedium
            color: Theme.surfaceText
        }

        StyledText {
            id: percentLabel
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.scalePercent + "%"
            font.pixelSize: Theme.fontSizeXLarge
            font.weight: Theme.fontWeightMedium
            color: Theme.primary
        }
    }

    DSlider {
        id: scaleSlider

        width: parent.width
        minimum: 50
        maximum: 200
        step: 1
        wheelStep: 5
        size: "l"
        showValue: false
        enabled: root.islandBar !== null
        onSliderValueChanged: newValue => root.applyScale(newValue)
    }

    Binding {
        target: scaleSlider
        property: "value"
        value: root.scalePercent
        restoreMode: Binding.RestoreNone
    }

    Row {
        width: parent.width
        spacing: Theme.spacingS

        Repeater {
            model: [80, 100, 120, 140, 160]

            DButton {
                text: modelData + "%"
                variant: root.scalePercent === modelData ? "filled" : "tonal"
                onClicked: root.applyScale(modelData)
            }
        }
    }

    Row {
        width: parent.width
        spacing: Theme.spacingS

        DButton {
            text: I18n.tr("恢复 100%")
            variant: "outlined"
            onClicked: root.applyScale(100)
        }
    }

    StyledText {
        width: parent.width
        text: I18n.tr("范围 50% 到 200%。档位不够细就拖滑块，也可以走 IPC：dms ipc call islandTuner status / set 130 / reset / open。")
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.surfaceTextSecondary
        wrapMode: Text.WordWrap
    }
}
