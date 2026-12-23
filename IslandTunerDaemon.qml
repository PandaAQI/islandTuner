import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Modules.Plugins

Item {
    id: root

    property var pluginService: null
    property string pluginId: "islandTuner"

    function _isIslandEntry(entry) {
        if (typeof entry === "string")
            return entry === "island";
        return entry?.id === "island" || entry?.widgetId === "island";
    }

    function _hasIslandWidget(config) {
        const sections = ["leftWidgets", "centerWidgets", "rightWidgets"];
        for (let i = 0; i < sections.length; i++) {
            const entries = config?.[sections[i]] || [];
            if (entries.some(entry => root._isIslandEntry(entry)))
                return true;
        }
        return false;
    }

    function islandBarConfig() {
        const configs = SettingsData.barConfigs || [];
        for (const cfg of configs) {
            if (SettingsData.isIslandBarConfig(cfg))
                return cfg;
        }
        for (const cfg of configs) {
            if (root._hasIslandWidget(cfg))
                return cfg;
        }
        return configs[0] || null;
    }

    function currentPercent() {
        const bar = root.islandBarConfig();
        if (!bar)
            return 100;
        const value = Number(SettingsData.islandSettings(bar)?.islandHomeFontScale ?? 1.0);
        if (isNaN(value))
            return 100;
        return Math.round(Math.max(0.5, Math.min(2.0, value)) * 100);
    }

    function applyPercent(percent) {
        const bar = root.islandBarConfig();
        const numeric = Number(percent);
        if (!bar || isNaN(numeric))
            return -1;
        const clamped = Math.max(50, Math.min(200, Math.round(numeric)));
        if (clamped === root.currentPercent())
            return clamped;
        SettingsData.setIslandSettings(bar.id, {
            "islandHomeFontScale": clamped / 100
        });
        return clamped;
    }

    IpcHandler {
        target: "islandTuner"

        function status(): string {
            const bar = root.islandBarConfig();
            if (!bar)
                return "ISLAND_TUNER_NO_ISLAND_BAR";
            return bar.id + ":" + root.currentPercent() + "%";
        }

        function set(percent: string): string {
            const applied = root.applyPercent(percent);
            if (applied < 0)
                return "ISLAND_TUNER_SET_FAILED";
            return "ISLAND_TUNER_SET:" + applied + "%";
        }

        function reset(): string {
            const applied = root.applyPercent(100);
            if (applied < 0)
                return "ISLAND_TUNER_RESET_FAILED";
            return "ISLAND_TUNER_RESET:100%";
        }

        function open(): string {
            PopoutService.openSettingsWithTab("plugin:islandTuner");
            return "ISLAND_TUNER_SETTINGS_OPEN";
        }
    }

    Component.onCompleted: {
        console.info("islandTuner daemon loaded, scale:", root.currentPercent() + "%");
    }
}
