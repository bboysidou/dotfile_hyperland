pragma ComponentBehavior: Bound

import QtQuick
import qs.core.config
import qs.core.helpers
import qs.services

PathView {
    id: root

    property string search: ""
    property int visibleItems: 1
    property bool live: false

    readonly property real inset: root.count === 2 ? root.itemWidth / 2 : 0

    readonly property var entries: Wallpaper.query(root.search, root.live)
    readonly property string selected: root.entries[root.currentIndex] ?? ""
    readonly property int itemWidth: Appearance.launcher.wallpaperItemWidth + Appearance.launcher.wallpaperItemPadding * 2

    signal activated(string path)

    function sync(): string {
        const index = root.search ? 0 : Math.max(0, root.entries.indexOf(WallpaperLayout.committedFor(WallpaperLayout.target)));
        root.currentIndex = index;
        return root.entries[index] ?? "";
    }

    function step(delta: int): void {
        if (root.entries.length === 0)
            return;

        root.currentIndex = Num.wrap(root.currentIndex, delta, root.entries.length);
        WallpaperLayout.preview(root.entries[root.currentIndex] ?? "");
    }

    model: root.entries

    onLiveChanged: root.sync()

    implicitWidth: (root.count > 0 ? root.visibleItems : 0) * root.itemWidth
    implicitHeight: Appearance.launcher.wallpaperItemWidth * Appearance.launcher.wallpaperAspect + Appearance.launcher.wallpaperLabelSpacing + Appearance.launcher.wallpaperLabelHeight + Appearance.launcher.wallpaperItemPadding * 2

    pathItemCount: root.visibleItems
    highlightMoveDuration: Appearance.anim.durations.fastEffects
    cacheItemCount: 4
    snapMode: PathView.SnapToItem
    preferredHighlightBegin: 0.5
    preferredHighlightEnd: 0.5
    highlightRangeMode: PathView.StrictlyEnforceRange

    Component.onCompleted: root.sync()
    Component.onDestruction: WallpaperLayout.stopPreview()

    onEntriesChanged: {
        const path = root.sync();
        if (root.search)
            WallpaperLayout.preview(path);
    }
    onMovementEnded: WallpaperLayout.preview(root.entries[root.currentIndex] ?? "")

    Connections {
        target: WallpaperLayout

        function onTargetChanged(): void {
            root.sync();
        }

        function onLinkedChanged(): void {
            root.sync();
        }
    }

    delegate: WallpaperCard {
        onClicked: root.activated(modelData)
    }

    path: Path {
        startX: root.inset
        startY: root.height / 2

        PathAttribute {
            name: "z"
            value: 0
        }
        PathLine {
            x: root.width / 2
            relativeY: 0
        }
        PathAttribute {
            name: "z"
            value: 1
        }
        PathLine {
            x: root.width - root.inset
            relativeY: 0
        }
    }
}
