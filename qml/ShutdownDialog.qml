import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import Cutefish.StatusBar 1.0

ControlCenterDialog {
    id: control

    width: 340
    height: _mainLayout.implicitHeight + 32

    property point position: Qt.point(0, 0)
    property var margin: 4

    onWidthChanged: adjustCorrectLocation()
    onHeightChanged: adjustCorrectLocation()
    onPositionChanged: adjustCorrectLocation()

    color: "transparent"

    function adjustCorrectLocation() {
        var posX = control.position.x
        if (posX + control.width >= StatusBar.screenRect.x + StatusBar.screenRect.width)
            posX = StatusBar.screenRect.x + StatusBar.screenRect.width - control.width - control.margin
        control.x = posX
        control.y = control.margin + 25
    }

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: rootItem.darkMode ? "#3C3C3C" : "#F0F0F0"
        opacity: 0.95
        border.width: 1
        border.color: rootItem.darkMode ? Qt.rgba(1,1,1,0.15) : Qt.rgba(0,0,0,0.12)
    }

    ColumnLayout {
        id: _mainLayout
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        Label {
            text: qsTr("Power")
            font.bold: true
            font.pointSize: 13
            color: rootItem.textColor
            leftPadding: 4
        }

        GridLayout {
            columns: 3
            columnSpacing: 10
            rowSpacing: 10
            Layout.fillWidth: true

            Repeater {
                model: [
                    { label: qsTr("Shutdown"),   icon: "system-shutdown",    action: "shutdown" },
                    { label: qsTr("Reboot"),      icon: "system-reboot",      action: "reboot" },
                    { label: qsTr("Log Out"),     icon: "system-log-out",     action: "logout" },
                    { label: qsTr("Lock"),        icon: "system-lock-screen", action: "lockScreen" },
                    { label: qsTr("Suspend"),     icon: "system-suspend",     action: "suspend" },
                ]

                delegate: Rectangle {
                    width: 90; height: 80
                    radius: 8
                    color: _ma.containsPress
                           ? (rootItem.darkMode ? Qt.rgba(1,1,1,0.25) : Qt.rgba(0,0,0,0.15))
                           : (rootItem.darkMode ? Qt.rgba(1,1,1,0.08) : Qt.rgba(0,0,0,0.05))
                    border.width: 1
                    border.color: rootItem.darkMode ? Qt.rgba(1,1,1,0.1) : Qt.rgba(0,0,0,0.08)

                    Column {
                        anchors.centerIn: parent
                        spacing: 6

                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 28; height: 28
                            sourceSize: Qt.size(width, height)
                            source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + modelData.icon + ".svg"
                            antialiasing: true
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: modelData.label
                            color: rootItem.textColor
                            font.pixelSize: 11
                        }
                    }

                    MouseArea {
                        id: _ma
                        anchors.fill: parent
                        onClicked: {
                            control.visible = false
                            actions[modelData.action]()
                        }
                    }
                }
            }
        }
    }

    PowerActions { id: actions }
}
