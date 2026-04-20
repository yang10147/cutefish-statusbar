import QtQuick
import QtQuick.Controls
import QtQuick.Window
import QtQuick.Layouts
import Cutefish.StatusBar 1.0

ControlCenterDialog {
    id: control

    width: 400
    height: _mainLayout.implicitHeight + 24

    property var margin: 4
    property point position: Qt.point(0, 0)
    property string volumeIconName: "audio-volume-high-symbolic"
    property bool defaultSink: false  // exposed for main.qml compatibility

    onWidthChanged: adjustCorrectLocation()
    onHeightChanged: adjustCorrectLocation()
    onPositionChanged: adjustCorrectLocation()

    color: "transparent"

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    Appearance { id: appearance }
    Notifications { id: notifications }
    Brightness { id: brightness }
    ProcessProvider { id: localProcess }

    // VolumeManager 单例，通过 DBus 连接 cutefish-core/settings-daemon
    property int volumeValue: VolumeManager.isValid ? VolumeManager.volume : 50
    property bool volumeMuted: VolumeManager.isValid ? VolumeManager.isMute : false

    Connections {
        target: VolumeManager
        function onVolumeChanged() {
            control.volumeValue = VolumeManager.volume
            control.updateVolumeIcon()
        }
        function onMuteChanged() {
            control.volumeMuted = VolumeManager.isMute
            control.updateVolumeIcon()
        }
    }

    function updateVolumeIcon() {
        if (volumeMuted || volumeValue <= 0)
            volumeIconName = "audio-volume-muted-symbolic"
        else if (volumeValue <= 25)
            volumeIconName = "audio-volume-low-symbolic"
        else if (volumeValue <= 75)
            volumeIconName = "audio-volume-medium-symbolic"
        else
            volumeIconName = "audio-volume-high-symbolic"
    }

    function adjustCorrectLocation() {
        var posX = control.position.x
        if (posX + control.width >= StatusBar.screenRect.x + StatusBar.screenRect.width)
            posX = StatusBar.screenRect.x + StatusBar.screenRect.width - control.width - control.margin
        control.x = posX
        control.y = control.margin + 25  // below statusbar
    }

    // Background
    Rectangle {
        id: _background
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
        anchors.margins: 12
        spacing: 10

        // Header
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: qsTr("Control Center")
                font.bold: true
                font.pointSize: 13
                color: rootItem.textColor
                Layout.fillWidth: true
                leftPadding: 4
            }
            ToolButton {
                text: "⚙"
                font.pointSize: 14
                onClicked: { control.visible = false; localProcess.startDetached("cutefish-settings", []) }
            }
        }

        // Quick toggles grid
        Rectangle {
            Layout.fillWidth: true
            height: toggleGrid.implicitHeight + 16
            radius: 8
            color: rootItem.darkMode ? Qt.rgba(1,1,1,0.1) : Qt.rgba(0,0,0,0.06)

            GridLayout {
                id: toggleGrid
                anchors.fill: parent
                anchors.margins: 8
                columns: 4
                columnSpacing: 6
                rowSpacing: 6

                // Dark mode
                Rectangle {
                    width: 80; height: 60
                    radius: 8
                    color: appearance.isDarkMode
                           ? (rootItem.darkMode ? Qt.rgba(1,1,1,0.25) : Qt.rgba(0,0,0,0.15))
                           : (rootItem.darkMode ? Qt.rgba(1,1,1,0.08) : Qt.rgba(0,0,0,0.04))
                    border.width: 1
                    border.color: rootItem.darkMode ? Qt.rgba(1,1,1,0.1) : Qt.rgba(0,0,0,0.08)

                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 20; height: 20
                            source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "dark-mode.svg"
                            sourceSize: Qt.size(width, height)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Dark")
                            color: rootItem.textColor
                            font.pixelSize: 10
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: appearance.switchDarkMode(!appearance.isDarkMode)
                    }
                }

                // Do not disturb
                Rectangle {
                    width: 80; height: 60
                    radius: 8
                    color: notifications.doNotDisturb
                           ? (rootItem.darkMode ? Qt.rgba(1,1,1,0.25) : Qt.rgba(0,0,0,0.15))
                           : (rootItem.darkMode ? Qt.rgba(1,1,1,0.08) : Qt.rgba(0,0,0,0.04))
                    border.width: 1
                    border.color: rootItem.darkMode ? Qt.rgba(1,1,1,0.1) : Qt.rgba(0,0,0,0.08)

                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 20; height: 20
                            source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "do-not-disturb.svg"
                            sourceSize: Qt.size(width, height)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("DnD")
                            color: rootItem.textColor
                            font.pixelSize: 10
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: notifications.doNotDisturb = !notifications.doNotDisturb
                    }
                }

                // Screenshot
                Rectangle {
                    width: 80; height: 60
                    radius: 8
                    color: rootItem.darkMode ? Qt.rgba(1,1,1,0.08) : Qt.rgba(0,0,0,0.04)
                    border.width: 1
                    border.color: rootItem.darkMode ? Qt.rgba(1,1,1,0.1) : Qt.rgba(0,0,0,0.08)

                    Column {
                        anchors.centerIn: parent
                        spacing: 4
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 20; height: 20
                            source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "screenshot.svg"
                            sourceSize: Qt.size(width, height)
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("Screenshot")
                            color: rootItem.textColor
                            font.pixelSize: 10
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: { control.visible = false; localProcess.startDetached("cutefish-screenshot", ["-d", "500"]) }
                    }
                }
            }
        }

        // Brightness slider
        RowLayout {
            Layout.fillWidth: true
            visible: brightness.enabled
            spacing: 8

            Image {
                width: 16; height: 16
                sourceSize: Qt.size(width, height)
                source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "brightness.svg"
                smooth: false
            }

            Slider {
                id: brightnessSlider
                Layout.fillWidth: true
                from: 1; to: 100; stepSize: 1
                value: brightness.value
                Timer {
                    id: brightnessTimer
                    interval: 100; repeat: false
                    onTriggered: brightness.setValue(brightnessSlider.value)
                }
                onMoved: brightnessTimer.start()
            }

            Label {
                text: Math.round(brightnessSlider.value) + "%"
                color: rootItem.textColor
                font.pixelSize: 11
            }
        }

        // Volume slider
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                width: 16; height: 16
                sourceSize: Qt.size(width, height)
                source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + control.volumeIconName + ".svg"
                smooth: false
            }

            Slider {
                id: volumeSlider
                Layout.fillWidth: true
                from: 0; to: 100; stepSize: 1
                value: control.volumeValue
                onMoved: {
                    control.volumeValue = value
                    control.updateVolumeIcon()
                    if (VolumeManager.isValid)
                        VolumeManager.setVolume(Math.round(value))
                }
            }

            Label {
                text: Math.round(volumeSlider.value) + "%"
                color: rootItem.textColor
                font.pixelSize: 11
            }
        }

        // Date + battery row
        RowLayout {
            Layout.fillWidth: true

            Label {
                color: rootItem.textColor
                font.pixelSize: 12
                Timer {
                    interval: 60000; repeat: true; running: true; triggeredOnStart: true
                    onTriggered: parent.text = new Date().toLocaleDateString(Qt.locale(), Locale.LongFormat)
                }
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                visible: battery.available
                spacing: 4
                Image {
                    width: 22; height: 16
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + battery.iconSource
                    antialiasing: true
                }
                Label {
                    text: battery.chargePercent + "%"
                    color: rootItem.textColor
                    font.pixelSize: 12
                }
            }
        }
    }
}
