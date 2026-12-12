import QtQuick

Item {
    id: lockScreen
    signal loginRequested

    property date now: new Date()

    Timer {
        interval: 1000
        running: lockScreen.visible && lockScreen.opacity > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: lockScreen.now = new Date()
    }

    // Clock under the centred logo (logo is drawn by Main): Bodoni digits
    // set over the ghosted weekday.
    Item {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height / 2 + 70
        width: Math.max(weekday.implicitWidth, time.implicitWidth)
        height: weekday.implicitHeight

        Text {
            id: weekday
            anchors.centerIn: parent
            text: Qt.formatDate(lockScreen.now, "dddd").toUpperCase()
            font.family: "Bodoni Moda"
            font.pixelSize: 150
            font.letterSpacing: -4
            color: "#9db4bc"
            opacity: 0.55
        }
        Text {
            id: time
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 6
            text: Qt.formatTime(lockScreen.now, "HH:mm")
            font.family: "Bodoni Moda"
            font.pixelSize: 128
            color: "#0b0d14"
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clock.bottom
        anchors.topMargin: 8
        spacing: 14
        Text {
            text: "//"
            font.family: "IBM Plex Mono"
            font.pixelSize: 13
            color: "#2340e0"
        }
        Text {
            text: Qt.formatDate(lockScreen.now, "d MMMM yyyy")
            font.family: "IBM Plex Sans"
            font.italic: true
            font.pixelSize: 16
            color: "#3b4255"
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 44
        spacing: 12
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            radius: 8
            color: "#0b0d14"
            Text {
                anchors.centerIn: parent
                text: "3"
                font.family: "IBM Plex Sans"
                font.pixelSize: 10
                font.weight: Font.Bold
                color: "#ffffff"
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: "PRESS ANY KEY TO ENTER THE GALLERIA"
            font.family: "IBM Plex Mono"
            font.pixelSize: 11
            font.letterSpacing: 1.6
            color: "#3b4255"
        }
    }

    MouseArea {
        id: lockScreenMouseArea
        hoverEnabled: true
        anchors.fill: parent
        onClicked: lockScreen.loginRequested()
    }

    Keys.onPressed: function (event) {
        if (event.key === Qt.Key_CapsLock) {
            root.capsLockOn = !root.capsLockOn;
        }

        if (event.key === Qt.Key_Escape) {
            event.accepted = false;
            return;
        } else {
            lockScreen.loginRequested();
        }
        event.accepted = true;
    }
}
