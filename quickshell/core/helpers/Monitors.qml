pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property string focused: Hyprland.focusedMonitor?.name ?? Quickshell.screens[0]?.name ?? ""

    function occupied(screen): bool {
        return (Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.length ?? 0) > 0;
    }

    function covered(screen): bool {
        return Hyprland.monitorFor(screen)?.activeWorkspace?.toplevels.values.some(t => t.wayland?.fullscreen ?? false) ?? false;
    }
}
