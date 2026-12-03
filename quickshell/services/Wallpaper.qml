pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core.config
import qs.core.helpers

Singleton {
    id: root

    readonly property string stateDir: `${Paths.state}/${Appearance.state.dir}`
    readonly property string statePath: `${root.stateDir}/${Appearance.wallpaper.stateFile}`
    readonly property string imageDir: `${Paths.home}/${Appearance.wallpaper.dir}`

    property bool ready: false
    property bool missing: false
    property string current: ""
    property string committed: ""
    property var paths: []
    property var scenes: []
    property var videos: []

    function set(path: string): void {
        if (!path || path === root.committed)
            return;

        root.committed = path;
        root.current = path;
        state.setText(path);
    }

    function preview(path: string): void {
        if (path)
            root.current = path;
    }

    function stopPreview(): void {
        root.current = root.committed;
    }

    function name(path: string): string {
        return Paths.basename(path);
    }

    function query(search: string, live: bool): var {
        const pool = root.paths.filter(path => root.isLive(path) === live);
        if (!search)
            return pool;

        return pool.filter(path => Str.contains(root.name(path), search));
    }

    function isImage(path: string): bool {
        return Appearance.wallpaper.extensions.includes(Paths.extension(path));
    }

    function stem(path: string): string {
        return path.slice(0, path.lastIndexOf("."));
    }

    function isScene(path: string): bool {
        return root.scenes.includes(root.stem(path));
    }

    function isVideo(path: string): bool {
        return root.videos.includes(root.stem(path));
    }

    function isLive(path: string): bool {
        return root.isScene(path) || root.isVideo(path) || Appearance.wallpaper.animatedExtensions.includes(Paths.extension(path));
    }

    function videoSource(path: string): string {
        return `${root.stem(path)}.${Appearance.wallpaper.videoExtension}`;
    }

    function apply(payload: string): void {
        const lines = payload.trim().split("\n").map(line => line.trim()).filter(line => line.length > 0);
        root.scenes = lines.filter(line => Paths.extension(line) === Appearance.wallpaper.sceneExtension).map(line => root.stem(line));
        root.videos = lines.filter(line => Paths.extension(line) === Appearance.wallpaper.videoExtension).map(line => root.stem(line));
        root.paths = lines.filter(line => root.isImage(line)).sort();
        const stills = root.paths.map(path => root.stem(path));
        const unstilled = root.videos.filter(stem => !stills.includes(stem));
        if (unstilled.length > 0)
            stillMaker.make(unstilled);
        root.fallback();
    }

    function fallback(): void {
        if (root.missing && !root.committed && root.paths.length > 0)
            root.set(root.paths[0]);
    }

    function discard(): void {
        root.missing = true;
        root.committed = "";
        root.current = "";
        root.fallback();
    }

    function refresh(): void {
        scan.running = true;
    }

    Process {
        id: prepare

        command: ["mkdir", "-p", root.stateDir]
        running: true

        onExited: root.ready = true
    }

    Process {
        id: scan

        command: ["find", "-L", root.imageDir, "-maxdepth", "1", "-type", "f"]

        stdout: StdioCollector {
            onStreamFinished: root.apply(text)
        }
    }

    Process {
        id: stillMaker

        function make(stems: var): void {
            stillMaker.command = ["sh", "-c", `for stem in "$@"; do ffmpeg -y -loglevel error -ss ${Appearance.wallpaper.stillSeek} -i "$stem.${Appearance.wallpaper.videoExtension}" -frames:v 1 -vf scale=${Appearance.wallpaper.stillWidth}:-2 "$stem.${Appearance.wallpaper.stillExtension}"; done`, "sh"].concat(stems);
            stillMaker.running = true;
        }

        onExited: root.refresh()
    }

    Process {
        id: verify

        command: ["test", "-f", root.committed]

        onExited: code => {
            if (code !== 0)
                root.discard();
        }
    }

    FileView {
        id: state

        path: root.ready ? root.statePath : ""
        atomicWrites: true
        watchChanges: true

        onFileChanged: reload()

        onLoaded: {
            const value = text().trim();

            if (value) {
                root.committed = value;
                root.current = value;
                verify.running = true;
            }
        }

        onLoadFailed: {
            root.missing = true;
            root.fallback();
        }
    }

    Component.onCompleted: root.refresh()
}
