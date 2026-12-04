pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.core.config
import qs.core.constants
import qs.core.enums

Singleton {
    id: root

    property string phase: SpeedPhase.idle
    property real download: 0
    property real upload: 0
    property real latency: 0
    property real jitter: 0
    property real loadedDown: 0
    property real loadedUp: 0
    property string source: ""
    property var history: []
    property string error: ""
    property var samples: []
    property bool queued: false
    property string stderrText: ""
    property real finishedAt: 0

    readonly property bool running: root.phase === SpeedPhase.ping || root.phase === SpeedPhase.down || root.phase === SpeedPhase.up
    readonly property var previous: root.history.length > 1 ? root.history[root.history.length - 2] : null
    readonly property real bloat: Math.max(0, Math.max(root.loadedDown, root.loadedUp) - root.latency)

    function start(): void {
        root.error = "";
        root.download = 0;
        root.upload = 0;
        root.latency = 0;
        root.jitter = 0;
        root.loadedDown = 0;
        root.loadedUp = 0;
        root.finishedAt = 0;

        if (worker.running) {
            root.queued = true;
            root.phase = SpeedPhase.idle;
            worker.running = false;
            return;
        }

        root.begin(SpeedPhase.ping);
    }

    function stop(): void {
        root.queued = false;
        if (root.running)
            root.phase = SpeedPhase.idle;
        worker.running = false;
    }

    function begin(next: string): void {
        root.phase = next;
        root.samples = [];
        root.stderrText = "";
        worker.command = Commands.speedTest.concat([next, String(Appearance.speedTest.phaseSeconds)]);
        worker.running = true;
    }

    function record(line: string): void {
        if (line.startsWith("S")) {
            root.source = line.slice(1);
            return;
        }

        if (line.startsWith("L")) {
            const loaded = parseFloat(line.slice(1));
            if (root.phase === SpeedPhase.down)
                root.loadedDown = loaded;
            else
                root.loadedUp = loaded;
            return;
        }

        if (root.phase === SpeedPhase.ping) {
            const [idle, spread] = line.split(" ").map(parseFloat);
            root.latency = idle;
            root.jitter = spread;
            return;
        }

        const value = parseFloat(line);
        if (!isFinite(value) || value < 0)
            return;

        root.samples = root.samples.concat([value]);
        if (root.phase === SpeedPhase.down)
            root.download = value;
        else if (root.phase === SpeedPhase.up)
            root.upload = value;
    }

    function settle(): void {
        const warmup = Appearance.speedTest.warmupSamples;
        const steady = root.samples.length > warmup ? root.samples.slice(warmup) : root.samples;
        const mean = steady.reduce((sum, value) => sum + value, 0) / Math.max(1, steady.length);

        if (root.phase === SpeedPhase.down)
            root.download = mean;
        else
            root.upload = mean;
    }

    function remember(): void {
        const entry = {
            at: root.finishedAt,
            down: root.download,
            up: root.upload,
            latency: root.latency,
            jitter: root.jitter,
            bloat: root.bloat,
            source: root.source
        };
        root.history = root.history.concat([entry]).slice(-Appearance.speedTest.historyKeep);
        historyFile.setText(JSON.stringify(root.history));
    }

    function finish(exitCode: int): void {
        if (root.queued) {
            root.queued = false;
            root.begin(SpeedPhase.ping);
            return;
        }

        if (!root.running)
            return;

        if (root.phase === SpeedPhase.ping) {
            root.begin(SpeedPhase.down);
            return;
        }

        if (exitCode !== 0) {
            root.error = root.stderrText || Appearance.speedTest.labelFailed;
            root.phase = SpeedPhase.idle;
            return;
        }

        root.settle();
        if (root.phase === SpeedPhase.down) {
            root.begin(SpeedPhase.up);
            return;
        }

        root.finishedAt = Date.now();
        root.remember();
        root.phase = SpeedPhase.done;
    }

    Process {
        id: worker

        stdout: SplitParser {
            onRead: data => root.record(data)
        }

        stderr: StdioCollector {
            onStreamFinished: {
                root.stderrText = text.trim();
                if (root.error !== "" && root.stderrText !== "")
                    root.error = root.stderrText;
            }
        }

        onExited: exitCode => root.finish(exitCode)
    }

    FileView {
        id: historyFile

        path: `${Prefs.stateDir}/${Appearance.speedTest.historyFile}`
        atomicWrites: true
        printErrors: false

        onLoaded: {
            try {
                root.history = JSON.parse(historyFile.text());
            } catch (parseError) {}
        }
    }
}
