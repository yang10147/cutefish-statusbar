import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Cutefish.StatusBar 1.0

ListView {
    id: trayView

    orientation: Qt.Horizontal
    layoutDirection: Qt.RightToLeft
    interactive: false
    clip: true
    spacing: 2

    property real itemWidth: rootItem.iconSize + 8

    Layout.fillHeight: true
    Layout.preferredWidth: count > 0 ? (itemWidth + 2) * count : 0

    model: SystemTrayModel { id: trayModel }

    moveDisplaced: Transition {
        NumberAnimation { properties: "x,y"; duration: 200; easing.type: Easing.InOutQuad }
    }

    // 把系统 iconName 映射到 statusbar 内置 qrc 图标
    function resolveBuiltinIcon(iconName, darkMode) {
        var prefix = "qrc:/images/" + (darkMode ? "dark/" : "light/")
        // WiFi 信号强度映射
        if (iconName.indexOf("nm-signal-100") >= 0 || iconName.indexOf("nm-signal-75") >= 0)
            return prefix + "network-wireless-connected-75.svg"
        if (iconName.indexOf("nm-signal-50") >= 0)
            return prefix + "network-wireless-connected-50.svg"
        if (iconName.indexOf("nm-signal-25") >= 0)
            return prefix + "network-wireless-connected-25.svg"
        if (iconName.indexOf("nm-signal-00") >= 0 || iconName.indexOf("nm-signal-0") >= 0)
            return prefix + "network-wireless-connected-00.svg"
        if (iconName.indexOf("nm-") >= 0 || iconName.indexOf("network-wireless") >= 0)
            return prefix + "network-wireless-connected-75.svg"
        // 有线网络
        if (iconName.indexOf("network-wired") >= 0)
            return prefix + "network-wired-activated.svg"
        // 蓝牙
        if (iconName.indexOf("bluetooth") >= 0)
            return prefix + "bluetooth-symbolic.svg"
        // fcitx 输入法各种状态图标
        if (iconName.indexOf("fcitx") >= 0 || iconName.indexOf("input-method") >= 0)
            return "qrc:/images/" + (darkMode ? "dark/" : "light/") + "notification-symbolic.svg"
        return ""
    }

    delegate: StandardItem {
        id: _trayItem

        property int dragItemIndex: index
        property bool dragStarted: false

        width: trayView.itemWidth
        height: ListView.view.height
        animationEnabled: true

        Drag.active: _trayItem.mouseArea.drag.active
        Drag.dragType: Drag.Automatic
        Drag.supportedActions: Qt.MoveAction
        Drag.hotSpot.x: iconItem.width / 2
        Drag.hotSpot.y: iconItem.height / 2
        Drag.onDragStarted: dragStarted = true
        Drag.onDragFinished: dragStarted = false

        onPositionChanged: {
            if (_trayItem.mouseArea.pressed) {
                _trayItem.mouseArea.drag.target = iconItem
                iconItem.grabToImage(function(result) {
                    _trayItem.Drag.imageSource = result.url
                })
            } else {
                _trayItem.mouseArea.drag.target = null
            }
        }
        onReleased: _trayItem.mouseArea.drag.target = null

        DropArea {
            anchors.fill: parent
            onEntered: drag => {
                if (drag.source)
                    trayModel.move(drag.source.dragItemIndex, _trayItem.dragItemIndex)
            }
        }

        // 1. 优先用系统图标主题（矢量）
        Image {
            id: iconItem
            anchors.centerIn: parent
            width: rootItem.iconSize
            height: width
            source: model.iconName ? "image://icontheme/" + model.iconName : ""
            sourceSize: Qt.size(width, height)
            antialiasing: true
            smooth: true
            visible: !dragStarted && status === Image.Ready
        }

        // 2. icontheme 失败 → 用内置 qrc 映射图标
        Image {
            id: iconBuiltin
            anchors.centerIn: parent
            width: rootItem.iconSize
            height: width
            source: iconItem.status !== Image.Ready
                    ? trayView.resolveBuiltinIcon(model.iconName || "", rootItem.darkMode)
                    : ""
            sourceSize: Qt.size(width, height)
            antialiasing: true
            smooth: true
            visible: !dragStarted && iconItem.status !== Image.Ready && status === Image.Ready
        }

        // 3. 内置映射也没有 → 用应用自提供的 iconPixmap（data URI）
        Image {
            id: iconPixmapItem
            anchors.centerIn: parent
            width: rootItem.iconSize
            height: width
            source: (iconItem.status !== Image.Ready && iconBuiltin.status !== Image.Ready && model.icon)
                    ? model.icon : ""
            sourceSize: Qt.size(width, height)
            antialiasing: true
            smooth: true
            visible: !dragStarted && iconItem.status !== Image.Ready
                     && iconBuiltin.status !== Image.Ready && status === Image.Ready
        }

        // 4. 全部失败才显示字母缩写
        Rectangle {
            anchors.centerIn: parent
            width: rootItem.iconSize
            height: width
            radius: 3
            color: Qt.rgba(1, 1, 1, 0.15)
            visible: !dragStarted
                     && iconItem.status !== Image.Ready
                     && iconBuiltin.status !== Image.Ready
                     && iconPixmapItem.status !== Image.Ready

            Text {
                anchors.centerIn: parent
                text: (model.title || "?").charAt(0).toUpperCase()
                color: rootItem.textColor
                font.pixelSize: parent.width * 0.6
                font.bold: true
            }
        }

        onClicked: mouse => {
            var pos = trayModel.popupPosition(_trayItem, mouse.x, mouse.y)
            if (mouse.button === Qt.LeftButton)
                trayModel.leftButtonClick(model.id, pos.x, pos.y)
            else if (mouse.button === Qt.RightButton)
                trayModel.rightButtonClick(model.id, _trayItem, pos.x, pos.y)
            else if (mouse.button === Qt.MiddleButton)
                trayModel.middleButtonClick(model.id, pos.x, pos.y)
        }

        popupText: model.toolTip ? model.toolTip : model.title
    }
}
