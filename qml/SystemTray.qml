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

        // 图标加载失败时显示文字缩写（fallback）
        Rectangle {
            anchors.centerIn: parent
            width: rootItem.iconSize
            height: width
            radius: 3
            color: Qt.rgba(1, 1, 1, 0.15)
            visible: !dragStarted && iconItem.status !== Image.Ready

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
