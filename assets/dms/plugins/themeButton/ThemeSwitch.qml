import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.Common
import qs.Modules.Plugins

// Freezes the picture on screen, switches every app behind it, then fades to the result.
PluginComponent {
    id: root

    property bool active: false
    property bool fading: false
    readonly property int hold: 260      // time for apps to redraw behind the frozen picture
    readonly property int fade: 180

    function flip() {
        if (active)
            return;
        active = true;
        safety.restart();
    }

    function apply() {
        if (!active || holdTimer.running || fading)
            return;
        safety.stop();
        const light = !Theme.isLightMode;
        // Terminals, Neovim, Claude Code, Firefox and GTK apps listen to this setting. Set it first instead of
        // after the shell has generated its color files.
        Quickshell.execDetached(["sh", "-c", light
            ? "gsettings set org.gnome.desktop.interface color-scheme default; gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3"
            : "gsettings set org.gnome.desktop.interface color-scheme prefer-dark; gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark"]);
        Theme.setLightMode(light, true, false);
        holdTimer.restart();
    }

    Timer { id: safety; interval: 150; onTriggered: root.apply() }          // no picture: switch anyway
    Timer { id: holdTimer; interval: root.hold; onTriggered: { root.fading = true; endTimer.restart(); } }
    Timer { id: endTimer; interval: root.fade + 40; onTriggered: { root.fading = false; root.active = false; } }

    IpcHandler {
        target: "themeSwitch"
        function toggle(): string { root.flip(); return "ok"; }
    }

    Variants {
        model: root.active ? Quickshell.screens : []

        delegate: PanelWindow {
            id: win
            required property ShellScreen modelData
            property int frames: 0
            screen: modelData
            color: "transparent"
            mask: Region {}
            WlrLayershell.namespace: "dms:theme-fade"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.exclusiveZone: -1
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            anchors { top: true; bottom: true; left: true; right: true }

            ScreencopyView {
                id: shot
                anchors.fill: parent
                captureSource: win.screen
                live: false
                paintCursor: false
                opacity: root.fading ? 0 : 1
                Behavior on opacity { NumberAnimation { duration: root.fade; easing.type: Easing.InOutQuad } }
            }
            // switch only once the frozen picture is really on screen
            FrameAnimation {
                running: shot.hasContent && win.frames < 3
                onTriggered: { win.frames += 1; if (win.frames === 3) root.apply(); }
            }
        }
    }
}
