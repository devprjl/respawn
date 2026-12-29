import QtQuick
import Quickshell
import qs.Common
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root
    pillClickAction: () => Quickshell.execDetached(["dms", "ipc", "call", "themeSwitch", "toggle"])
    horizontalBarPill: Component {
        DIcon { name: Theme.isLightMode ? "dark_mode" : "light_mode"; size: root.iconSize; color: Theme.surfaceText }
    }
    verticalBarPill: Component {
        DIcon { name: Theme.isLightMode ? "dark_mode" : "light_mode"; size: root.iconSize; color: Theme.surfaceText }
    }
}
