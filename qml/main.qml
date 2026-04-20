import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Window
import Cutefish.StatusBar 1.0

Item {
    id: rootItem

    property int iconSize: 16
    property bool darkMode: false
    property color textColor: darkMode ? "#FFFFFF" : "#000000"
    property var fontSize: rootItem.height ? rootItem.height / 3 : 1
    property var timeFormat: StatusBar.twentyFourTime ? "HH:mm" : "h:mm ap"

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    ToolTip {
        id: popupTips
        property string popupText: ""
        delay: 500; timeout: 3000
        contentItem: Text { text: popupTips.popupText; color: "#FFFFFF"; font.pixelSize: 12 }
        background: Rectangle { color: "#333333"; radius: 4 }
        function show() { visible = true }
        function hide() { visible = false }
    }

    BackgroundHelper {
        id: bgHelper
        onNewColor: (color, dark) => {
            background.color = color
            rootItem.darkMode = dark
        }

        Component.onCompleted: {
            var wp = StatusBar.wallpaperPath
            if (wp !== "") bgHelper.setBackgound(wp)
        }
    }

    Rectangle {
        id: background
        anchors.fill: parent
        color: "#E8E8E8"
        opacity: 0.70
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 6
        anchors.rightMargin: 6
        spacing: 2

        // 当前窗口标题
        Item {
            Layout.fillHeight: true
            Layout.preferredWidth: Math.min(acticityRow.implicitWidth + 12, rootItem.width / 3)
            Layout.minimumWidth: 10

            Row {
                id: acticityRow
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 4
                spacing: 5

                Image {
                    width: rootItem.iconSize; height: width
                    sourceSize: Qt.size(width, height)
                    source: acticity.icon ? "image://icontheme/" + acticity.icon : ""
                    visible: status === Image.Ready
                    antialiasing: true
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: acticity.title
                    color: rootItem.textColor
                    elide: Text.ElideRight
                    font.pointSize: rootItem.fontSize
                    visible: text !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, rootItem.width / 3 - 30)
                }
            }
        }

        // App 菜单（中间）
        Item {
            Layout.fillHeight: true
            Layout.fillWidth: true

            ListView {
                id: appMenuView
                anchors.fill: parent
                orientation: Qt.Horizontal
                spacing: 2
                visible: appMenuModel.visible
                interactive: false
                clip: true

                onVisibleChanged: { if (!visible) currentIndex = -1 }

                model: AppMenuModel {
                    id: appMenuModel
                    onRequestActivateIndex: appMenuApplet.requestActivateIndex(appMenuView.currentIndex)
                    Component.onCompleted: appMenuView.model = appMenuModel
                }

                AppMenuApplet {
                    id: appMenuApplet
                    model: appMenuModel
                }

                Component.onCompleted: {
                    appMenuApplet.buttonGrid = appMenuView
                    appMenuApplet.requestActivateIndex.connect(function(index) {
                        var idx = Math.max(0, Math.min(appMenuView.count - 1, index))
                        var button = appMenuView.itemAtIndex(idx)
                        if (button) button.clicked(null)
                    })
                    appMenuApplet.mousePosChanged.connect(function(x, y) {
                        var item = itemAt(x, y)
                        if (item) item.clicked(null)
                    })
                }

                delegate: StandardItem {
                    id: _menuItem
                    width: _actionText.width + 10
                    height: ListView.view.height
                    checked: appMenuApplet.currentIndex === index

                    onClicked: {
                        appMenuApplet.trigger(_menuItem, index)
                        checked = Qt.binding(() => appMenuApplet.currentIndex === index)
                    }

                    Text {
                        id: _actionText
                        anchors.centerIn: parent
                        color: rootItem.textColor
                        font.pointSize: rootItem.fontSize
                        text: {
                            var t = activeMenu
                            return t.replace(/([^&]*)&(.)([^&]*)/g, (m, p1, p2, p3) => p1 + p2 + p3)
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: appMenuApplet.currentIndex !== -1
                        onPressed: parent.clicked(null)
                        onEntered: parent.clicked(null)
                    }
                }
            }
        }

        // 系统托盘
        SystemTray {}

        // 控制中心（音量+电池）
        StandardItem {
            id: controler
            checked: controlCenter.item && controlCenter.item.visible
            animationEnabled: true
            Layout.fillHeight: true
            Layout.preferredWidth: _controlerLayout.implicitWidth + 10

            onClicked: toggleDialog()

            function toggleDialog() {
                if (!controlCenter.item) return
                if (controlCenter.item.visible)
                    controlCenter.item.close()
                else {
                    controlCenter.item.position = Qt.point(0, 0)
                    controlCenter.item.position = mapToGlobal(0, 0)
                    controlCenter.item.open()
                }
            }

            Row {
                id: _controlerLayout
                anchors.centerIn: parent
                spacing: 5

                Image {
                    width: rootItem.iconSize; height: width
                    sourceSize: Qt.size(width, height)
                    source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "audio-volume-medium-symbolic.svg"
                    visible: source !== ""
                    asynchronous: true
                    antialiasing: true; smooth: false
                    anchors.verticalCenter: parent.verticalCenter
                }

                Row {
                    visible: battery.available
                    spacing: 3
                    anchors.verticalCenter: parent.verticalCenter

                    Image {
                        height: rootItem.iconSize; width: height + 6
                        sourceSize: Qt.size(width, height)
                        source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + battery.iconSource
                        antialiasing: true; smooth: false
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: battery.chargePercent + "%"
                        font.pointSize: rootItem.fontSize
                        color: rootItem.textColor
                        visible: battery.showPercentage
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        // 关机
        StandardItem {
            id: shutdownItem
            animationEnabled: true
            Layout.fillHeight: true
            Layout.preferredWidth: 24
            checked: shutdownDialog.item && shutdownDialog.item.visible

            onClicked: {
                if (!shutdownDialog.item) return
                shutdownDialog.item.position = Qt.point(0, 0)
                shutdownDialog.item.position = mapToGlobal(0, 0)
                shutdownDialog.item.open()
            }

            Image {
                anchors.centerIn: parent
                width: rootItem.iconSize; height: width
                sourceSize: Qt.size(width, height)
                source: "qrc:/images/" + (rootItem.darkMode ? "dark/" : "light/") + "system-shutdown-symbolic.svg"
                asynchronous: true; antialiasing: true; smooth: false
            }
        }

        // 时间
        StandardItem {
            id: datetimeItem
            animationEnabled: true
            Layout.fillHeight: true
            Layout.preferredWidth: timeLabel.implicitWidth + 8

            onClicked: process.startDetached("cutefish-notificationd", ["-s"])

            Text {
                id: timeLabel
                anchors.centerIn: parent
                font.pointSize: rootItem.fontSize
                color: rootItem.textColor

                Timer {
                    interval: 1000; repeat: true; running: true; triggeredOnStart: true
                    onTriggered: {
                        timeLabel.text = new Date().toLocaleTimeString(Qt.locale(),
                            StatusBar.twentyFourTime ? rootItem.timeFormat : Locale.ShortFormat)
                    }
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        z: -1
        onDoubleClicked: acticity.toggleMaximize()
    }

    Loader {
        id: controlCenter
        sourceComponent: ControlCenter {}
        asynchronous: true
    }

    Loader {
        id: shutdownDialog
        sourceComponent: ShutdownDialog {}
        asynchronous: true
    }
}
