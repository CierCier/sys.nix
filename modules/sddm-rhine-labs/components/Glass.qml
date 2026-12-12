import QtQuick

// Frosted glass panel: the item behind it blurred, washed white, with a
// hairline white edge. Shared by the login card, menu buttons and popups.
Item {
    id: glass

    property Item source
    property real radius: 14
    property real wash: 0.62

    BlurCard {
        anchors.fill: parent
        source: glass.source
        blurAmount: 56
        brightness: 0
        borderRadius: glass.radius
        visible: glass.source !== null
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
