// PHOENIX top-centred island prototype.
// A transparent 3 px hover sensor wakes the pill; the visible surface retracts after the pointer leaves.
pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Window
import qs.components
import qs.components.controls
import qs.services
import qs.config

Window {
    id: root
    objectName: "phoenixIsland"
    title: "PHOENIX Island"
    transientParent: null
    flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
        | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
    color: "transparent"

    required property var shellWindow

    readonly property int compactWidth: 116
    readonly property int expandedWidth: 390
    readonly property int compactHeight: 30
    readonly property int expandedHeight: 40
    property bool revealed: false
    property bool expanded: false
    property bool pointerInside: false

    width: expanded ? expandedWidth : compactWidth
    height: expanded ? expandedHeight : compactHeight
    x: Math.round(Bridge.screenX + (Bridge.screenWidth - width) / 2)
    y: Bridge.screenY + Math.max(1, Config.border.thickness)
    visible: revealed

    Behavior on width {
        NumberAnimation {
            duration: Appearance.anim.durations.expressiveDefaultSpatial
            easing.type: Easing.OutCubic
        }
    }
    Behavior on height {
        NumberAnimation {
            duration: Appearance.anim.durations.expressiveDefaultSpatial
            easing.type: Easing.OutCubic
        }
    }

    function wake() {
        hideTimer.stop();
        revealed = true;
    }
    function scheduleHide() {
        if (!pointerInside)
            hideTimer.restart();
    }
    function dismiss() {
        expanded = false;
        revealed = false;
    }

    Timer {
        id: hideTimer
        interval: 850
        repeat: false
        onTriggered: if (!root.pointerInside) root.dismiss()
    }

    // Transparent activation zone: no buttons are accepted, so normal desktop clicks pass through.
    Window {
        id: wakeZone
        transientParent: null
        flags: Qt.Tool | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
            | Qt.NoDropShadowWindowHint | Qt.WindowDoesNotAcceptFocus
        color: "transparent"
        width: 144
        height: 3
        x: Math.round(Bridge.screenX + (Bridge.screenWidth - width) / 2)
        y: Bridge.screenY
        visible: true

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
            onEntered: root.wake()
            onExited: root.scheduleHide()
        }
    }

    StyledRect {
        anchors.fill: parent
        radius: Appearance.rounding.full
        color: Qt.rgba(0.055, 0.065, 0.095, 0.94)
        border.width: 1
        border.color: Qt.rgba(0.52, 0.62, 0.82, 0.38)

        Row {
            anchors.fill: parent
            anchors.leftMargin: 15
            anchors.rightMargin: 13
            spacing: 10

            Item {
                width: 7
                height: parent.height
                Rectangle {
                    anchors.centerIn: parent
                    width: 6
                    height: 6
                    radius: 3
                    color: "#70DFFF"
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "P H O E N I X"
                color: "#F1F3FA"
                font.pixelSize: 10
                font.weight: Font.DemiBold
                visible: !root.expanded
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "PHOENIX"
                color: "#F1F3FA"
                font.pixelSize: 10
                font.weight: Font.DemiBold
                visible: root.expanded
            }

            Item {
                width: root.expanded ? 150 : 0
                height: parent.height
                visible: root.expanded

                Row {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 16

                    Item {
                        width: 54
                        height: 28
                        Row {
                            anchors.centerIn: parent
                            spacing: 5
                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "apps"
                                color: "#8DDFFF"
                                font.pixelSize: 17
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "APPS"
                                color: "#DCE5F5"
                                font.pixelSize: 9
                                font.weight: Font.DemiBold
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            z: 2
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.shellWindow.openMode("palette");
                                root.dismiss();
                            }
                        }
                    }

                    Item {
                        width: 78
                        height: 28
                        Row {
                            anchors.centerIn: parent
                            spacing: 5
                            MaterialIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "settings"
                                color: "#B9A5FF"
                                font.pixelSize: 16
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "SETTINGS"
                                color: "#DCE5F5"
                                font.pixelSize: 9
                                font.weight: Font.DemiBold
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            z: 2
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.shellWindow.openMode("settings");
                                root.dismiss();
                            }
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        z: 1
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        onEntered: {
            root.pointerInside = true;
            hideTimer.stop();
        }
        onExited: {
            root.pointerInside = false;
            root.scheduleHide();
        }
        onClicked: root.expanded = !root.expanded
    }
}
