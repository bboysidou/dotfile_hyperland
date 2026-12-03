import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.core.components
import qs.core.config
import qs.core.enums
import qs.modules.launcher.components
import qs.services

RevealCard {
    id: root

    signal dismissed

    readonly property int carouselItemWidth: Appearance.launcher.wallpaperItemWidth + Appearance.launcher.wallpaperItemPadding * 2
    readonly property bool carouselMode: LauncherState.wallpaperMode || LauncherState.themeMode
    readonly property int carouselCount: LauncherState.themeMode ? Theme.query(LauncherState.search).length : Wallpaper.query(LauncherState.search, LauncherState.wallpaperTab === WallpaperTab.live).length

    readonly property int carouselItems: {
        const available = (root.parent?.width ?? 0) - Appearance.launcher.padding * 2;
        const fits = Math.floor(available / root.carouselItemWidth);
        const shown = Math.min(fits, Appearance.launcher.wallpaperMax, root.carouselCount);

        if (shown === 2)
            return Math.min(fits, 3);
        if (shown > 1 && shown % 2 === 0)
            return shown - 1;
        return Math.max(0, shown);
    }

    implicitWidth: root.carouselMode ? Math.max(Appearance.launcher.width, root.carouselItems * root.carouselItemWidth + Appearance.launcher.padding * 2) : Appearance.launcher.width
    implicitHeight: layout.implicitHeight + Appearance.launcher.padding * 2

    color: Colours.bar
    topLeftRadius: Appearance.border.rounding
    topRightRadius: Appearance.border.rounding
    bottomLeftRadius: 0
    bottomRightRadius: 0
    scaleFrom: Appearance.launcher.scaleFrom
    transformOrigin: Item.Bottom

    visible: root.revealed || root.opacity > 0

    onRevealedChanged: {
        if (root.revealed) {
            field.setText(LauncherState.search);
            field.focusInput();
        }
    }

    Connections {
        target: LauncherState

        function onSearchChanged(): void {
            if (field.text !== LauncherState.search)
                field.setText(LauncherState.search);
        }
    }

    Behavior on implicitWidth {
        Anim {
            type: AnimType.emphasizedSmall
        }
    }

    Behavior on implicitHeight {
        Anim {
            type: AnimType.emphasizedSmall
        }
    }

    Fillet {
        anchors.right: parent.left
        anchors.bottom: parent.bottom

        origin: Corner.topLeft
    }

    Fillet {
        anchors.left: parent.right
        anchors.bottom: parent.bottom

        origin: Corner.topRight
    }

    GridLayout {
        id: layout

        columns: 1
        rowSpacing: Appearance.launcher.spacing

        anchors.fill: parent
        anchors.margins: Appearance.launcher.padding

        WallpaperTabs {
            Layout.row: 0
            Layout.alignment: Qt.AlignHCenter

            visible: LauncherState.wallpaperMode
        }

        TextField {
            id: field

            Layout.row: LauncherState.wallpaperMode ? 6 : 1
            Layout.fillWidth: true

            placeholder: LauncherState.clipboardMode ? Appearance.clipboard.placeholder : LauncherState.themeMode ? Appearance.launcher.themePlaceholder : LauncherState.wallpaperMode ? Appearance.launcher.wallpaperPlaceholder : Appearance.launcher.placeholder
            icon: LauncherState.clipboardMode ? Icons.clipboard : LauncherState.themeMode ? Icons.palette : LauncherState.wallpaperMode ? Icons.wallpaper : Icons.launcherSearch
            gridNavigation: root.carouselMode
            removable: LauncherState.clipboardMode

            onEdited: text => LauncherState.edit(text)
            onNavigate: delta => content.item?.step(delta)
            onNavigateColumn: delta => content.item?.step(delta)
            onAccepted: {
                if (LauncherState.clipboardMode)
                    LauncherState.activateClip(content.item?.current ?? null);
                else if (LauncherState.themeMode)
                    LauncherState.activateTheme(content.item?.selected ?? "");
                else if (LauncherState.wallpaperMode)
                    LauncherState.activateWallpaper(content.item?.selected ?? "");
                else
                    LauncherState.activate(content.item?.current ?? null);
            }
            onRemoved: all => LauncherState.removeClip(content.item?.current ?? null, all)
            onChord: event => event.accepted = LauncherState.chordWallpaper(event.key, content.item?.selected ?? "")
            onCancelled: root.dismissed()
        }

        AnimLoader {
            id: content

            Layout.row: 2
            Layout.fillWidth: true
            Layout.preferredHeight: item?.implicitHeight ?? 0

            sourceComp: LauncherState.clipboardMode ? clipComp : LauncherState.themeMode ? themeComp : LauncherState.wallpaperMode ? wallpaperComp : appsComp
        }

        ScreenBar {
            Layout.row: 3
            Layout.alignment: Qt.AlignHCenter

            visible: LauncherState.wallpaperMode && Quickshell.screens.length > 1
        }

        FitBar {
            Layout.row: 4
            Layout.alignment: Qt.AlignHCenter

            visible: LauncherState.wallpaperMode && LauncherState.wallpaperTab === WallpaperTab.still && path !== ""
            path: LauncherState.wallpaperMode ? content.item?.selected ?? "" : ""
        }

        SceneOptions {
            Layout.row: 5
            Layout.fillWidth: true

            visible: LauncherState.wallpaperMode && LauncherState.wallpaperTab === WallpaperTab.live && Wallpaper.isScene(content.item?.selected ?? "")
        }

        StyledText {
            Layout.row: 7
            Layout.alignment: Qt.AlignHCenter

            visible: LauncherState.clipboardMode && Clipboard.entries.length > 0
            text: Appearance.clipboard.hint
            color: Colours.textMuted
            opacity: Appearance.clipboard.hintOpacity
            font.pixelSize: Appearance.clipboard.hintSize
        }
    }

    Component {
        id: appsComp

        AppList {
            search: LauncherState.search

            onActivated: entry => LauncherState.activate(entry)
        }
    }

    Component {
        id: wallpaperComp

        WallpaperStrip {
            search: LauncherState.search
            visibleItems: root.carouselItems
            live: LauncherState.wallpaperTab === WallpaperTab.live

            onActivated: path => LauncherState.activateWallpaper(path)
        }
    }

    Component {
        id: themeComp

        ThemeStrip {
            search: LauncherState.search
            visibleItems: root.carouselItems

            onActivated: name => LauncherState.activateTheme(name)
        }
    }

    Component {
        id: clipComp

        ClipList {
            search: LauncherState.search

            onActivated: entry => LauncherState.activateClip(entry)
        }
    }
}
