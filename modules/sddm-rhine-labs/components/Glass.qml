import QtQuick
import Qt5Compat.GraphicalEffects

// Frosted glass panel: a pre-blurred copy of the backdrop aligned under the
// panel, washed white, with a hairline white edge. Shared by the login card,
// menu buttons and popups. Nothing is blurred at runtime, so the panel costs
// nothing once drawn; the iGPU spent ~90% of its time on live blurs before.
Item {
    id: glass

    // The backdrop item the blurred image must line up with.
    property Item source
    property real radius: 14
    property real wash: 0.62

    // mapToItem is not reactive, so re-align when geometry or visibility changes.
    property point offset: Qt.point(0, 0)
    function align() {
        if (source)
            offset = mapToItem(source, 0, 0);
    }
    onXChanged: align()
    onYChanged: align()
    onWidthChanged: align()
    onHeightChanged: align()
    onVisibleChanged: align()
    Component.onCompleted: align()

    Item {
        anchors.fill: parent
        visible: glass.source !== null
        clip: true
        layer.enabled: true
        layer.effect: OpacityMask {
            maskSource: Rectangle {
                width: glass.width
                height: glass.height
                radius: glass.radius
            }
        }

        Image {
            x: -glass.offset.x
            y: -glass.offset.y
            width: glass.source ? glass.source.width : 0
            height: glass.source ? glass.source.height : 0
            source: "../art/sky-blur.jpg"
            fillMode: Image.PreserveAspectCrop
            smooth: true
        }
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "#ffffff"
        opacity: glass.wash
    }
    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.85)
    }
}
