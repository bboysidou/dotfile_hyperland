import QtQuick
import qs.core.config
import qs.core.enums
import qs.modules.launcher

Row {
    spacing: Appearance.launcher.fitSpacing

    FitChip {
        label: Appearance.launcher.tabStillLabel
        active: LauncherState.wallpaperTab === WallpaperTab.still

        onTriggered: LauncherState.wallpaperTab = WallpaperTab.still
    }

    FitChip {
        label: Appearance.launcher.tabLiveLabel
        active: LauncherState.wallpaperTab === WallpaperTab.live

        onTriggered: LauncherState.wallpaperTab = WallpaperTab.live
    }
}
