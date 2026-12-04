import QtQuick.Layouts
import qs.core.components
import qs.core.config
import qs.core.enums
import qs.modules.controlcenter
import qs.services

Pill {
    id: root

    trailing: Appearance.bar.pillMarginRight

    interactive: true

    onClicked: ControlState.toggle(ControlSection.notifications)

    Icon {
        font.pixelSize: Appearance.bar.iconSize
        text: Icons.notifNormal
    }

    StyledText {
        visible: NotifHistory.unread > 0

        text: NotifHistory.unread
    }
}
