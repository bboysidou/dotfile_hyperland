import QtQuick
import qs.core.enums

QtObject {
    readonly property int height: 34
    readonly property int width: 44
    readonly property int slotGap: 12
    readonly property string clockVerticalFormat: "HH\nmm"
    readonly property int paddingSide: 0
    readonly property int pillPaddingV: 2
    readonly property int pillPaddingH: 8
    readonly property int pillMarginRight: 10
    readonly property int workspaceMarginLeft: 8
    readonly property int workspaceMarginRight: 14
    readonly property int workspacesMinimum: 9
    readonly property int workspacePillSize: 16
    readonly property int workspacePillNumberedSize: 22
    readonly property int workspacePillActiveWidth: 40
    readonly property int workspacePillSpacing: 6
    readonly property int workspaceExtendDuration: 420
    readonly property real workspaceHoverScale: 1.15
    readonly property real workspacePressScale: 0.85
    readonly property int workspaceStaggerStep: 50
    readonly property int workspaceStaggerDelay: 100
    readonly property int workspaceWheelThreshold: 120
    readonly property int workspaceWheelReset: 200
    readonly property int archMarginLeft: 4
    readonly property int archMarginRight: 8
    readonly property int archIconSize: 16
    readonly property int iconSize: 16
    readonly property int ringSize: 16
    readonly property real ringRadiusRatio: 0.4
    readonly property real ringThicknessRatio: 0.16
    readonly property int ringMarginLeft: 2
    readonly property int usageWarning: 70
    readonly property int usageCritical: 90
    readonly property int usagePollInterval: 10000
    readonly property int usagePrimeDelay: 300
    readonly property int mousePollInterval: 300000
    readonly property string mouseLowIcon: "input-mouse"
    readonly property string mouseLowSummary: "Mouse battery low"
    readonly property string mouseLowBody: "%1% left"
    readonly property int mediaMarginLeft: 4
    readonly property int mediaMarginRight: 10
    readonly property int mediaTitleMaxWidth: 160
    readonly property int mediaFrameInterval: 100
    readonly property int mediaGapMin: 20
    readonly property int mediaPositionInterval: 1000
    readonly property int volumeMarginLeft: 8
    readonly property int trayIconSize: 16
    readonly property int traySpacing: 8
    readonly property real trayPassiveOpacity: 0.5
    readonly property int trayHitSize: 24
    readonly property int trayHitRounding: 8
    readonly property int trayTooltipGap: 14
    readonly property int trayTooltipPaddingH: 10
    readonly property int trayTooltipPaddingV: 6
    readonly property int trayTooltipRounding: 10
    readonly property string trayUnknownLabel: "Unknown"
    readonly property string clockFormat: "ddd, dd. MMM HH:mm"
    readonly property var entriesLeft: [BarEntry.osIcon, BarEntry.workspaces, BarEntry.idle, BarEntry.updates, BarEntry.media]
    readonly property var entriesCentre: [BarEntry.worldClock, BarEntry.prayers]
    readonly property var entriesRight: [BarEntry.tray, BarEntry.cpu, BarEntry.gpu, BarEntry.memory, BarEntry.mouseBattery, BarEntry.network, BarEntry.bluetooth, BarEntry.notifications, BarEntry.battery, BarEntry.volume]
    readonly property var entryOrder: entriesLeft.concat(entriesCentre, entriesRight).filter(entry => entry !== BarEntry.media).concat([BarEntry.media])
    readonly property var lockedEntries: [BarEntry.workspaces, BarEntry.worldClock, BarEntry.notifications]
    readonly property var entryLabels: [
        [BarEntry.workspaces, "Workspaces"],
        [BarEntry.idle, "Idle"],
        [BarEntry.updates, "Updates"],
        [BarEntry.media, "Media"],
        [BarEntry.worldClock, "Clock"],
        [BarEntry.prayers, "Prayer times"],
        [BarEntry.tray, "System tray"],
        [BarEntry.cpu, "CPU"],
        [BarEntry.gpu, "GPU"],
        [BarEntry.memory, "Memory"],
        [BarEntry.mouseBattery, "Mouse battery"],
        [BarEntry.network, "Network"],
        [BarEntry.bluetooth, "Bluetooth"],
        [BarEntry.notifications, "Notifications"],
        [BarEntry.battery, "Battery"],
        [BarEntry.volume, "Volume"]
    ]
}
