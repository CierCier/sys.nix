import QtQuick

// Backdrop: Kristen under the open sky (Lone Trail CG 38_i12), blurred on the
// lock screen, with a star-chart rig and scattered Bodoni capitals there.
Item {
    id: backdrop

    property bool animate: true
    // 1 on the lock screen; the login screen hides the rig and capitals.
    property real loud: 1.0

    readonly property color paper: "#f6f8fc"
    readonly property color ink: "#0b0d14"
    readonly property color blue: "#2340e0"
    readonly property color ghost: "#9db4bc"
    // Centre of the armillary sphere in the hero image.
    readonly property real sphereX: width * 0.5
    readonly property real sphereY: height * 0.28

    Behavior on loud {
        NumberAnimation {
            duration: 900
            easing.type: Easing.OutExpo
        }
    }

    Rectangle {
        anchors.fill: parent
        color: backdrop.paper
    }

    Image {
        anchors.fill: parent
        source: "../art/sky.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        // Fully covered by the blurred copy on the lock screen.
        visible: backdrop.loud < 1
    }

    // Pre-blurred copy faded in on the lock screen (follows loud). A static
    // image instead of a live blur keeps the iGPU idle.
    Image {
        anchors.fill: parent
        source: "../art/sky-blur.jpg"
        fillMode: Image.PreserveAspectCrop
        smooth: true
        opacity: backdrop.loud
        visible: opacity > 0
    }

    // Slow dotted orbit, lock screen only.
    Item {
        id: orbit
        opacity: backdrop.loud
        x: backdrop.sphereX - width / 2
        y: backdrop.sphereY - height / 2
        width: backdrop.height * 0.9
        height: width

        // One turn per 4 minutes, stepped at 20 fps: an animation redraws the
        // whole screen every frame (144 Hz cost a third of the iGPU), and steps
        // this small look continuous. Stops once hidden.
        Timer {
            interval: 50
            repeat: true
            running: backdrop.animate && backdrop.loud > 0
            onTriggered: orbit.rotation = (orbit.rotation + 0.075) % 360
        }

        Canvas {
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onPaint: {
                const g = getContext("2d");
                g.reset();
                const c = width / 2, r = width / 2 - 2;
                g.fillStyle = "rgba(11, 13, 20, 0.55)";
                for (let i = 0; i < 180; i++) {
                    const a = i / 180 * Math.PI * 2;
                    if (i % 30 > 22)
                        continue;
                    g.beginPath();
                    g.arc(c + Math.cos(a) * r, c + Math.sin(a) * r, i % 15 === 0 ? 2.2 : 1.1, 0, Math.PI * 2);
                    g.fill();
                }
            }
        }
    }

    Item {
        anchors.fill: parent
        opacity: backdrop.loud

    // The rig: constellation nodes joined by hairlines, construction circles,
    // crosshairs and a tick ruler.
    Canvas {
        id: rig
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            const g = getContext("2d");
            g.reset();
            const W = width, H = height;
            const line = "rgba(20, 30, 80, 0.38)";
            // Nodes as fractions of the frame, with circle radii in px.
            const nodes = [[0.06, 0.62, 0], [0.24, 0.44, 22], [0.33, 0.36, 46], [0.5, 0.28, 0], [0.64, 0.47, 30], [0.71, 0.43, 14], [0.95, 0.31, 0], [0.82, 0.66, 18]];
            const edges = [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [4, 7]];
            g.lineWidth = 1;
            g.strokeStyle = line;
            for (const [a, b] of edges) {
                g.beginPath();
                g.moveTo(nodes[a][0] * W, nodes[a][1] * H);
                g.lineTo(nodes[b][0] * W, nodes[b][1] * H);
                g.stroke();
            }
            for (const [x, y, r] of nodes) {
                if (r === 0)
                    continue;
                g.beginPath();
                g.arc(x * W, y * H, r, 0, Math.PI * 2);
                g.stroke();
                g.beginPath();
                g.arc(x * W, y * H, 2.5, 0, Math.PI * 2);
                g.fillStyle = "rgba(11, 13, 20, 0.8)";
                g.fill();
            }
            // Long diagonal guides that run off the frame.
            g.strokeStyle = "rgba(20, 30, 80, 0.22)";
            for (const [x0, y0, x1, y1] of [[-0.05, 0.86, 0.42, 0.2], [0.58, 0.05, 1.05, 0.58], [0.0, 0.3, 0.5, 0.95]]) {
                g.beginPath();
                g.moveTo(x0 * W, y0 * H);
                g.lineTo(x1 * W, y1 * H);
                g.stroke();
            }
            // Crosshairs.
            g.strokeStyle = "rgba(35, 64, 224, 0.7)";
            for (const [x, y] of [[0.3, 0.2], [0.83, 0.68]]) {
                g.beginPath();
                g.moveTo(x * W - 18, y * H);
                g.lineTo(x * W + 18, y * H);
                g.moveTo(x * W, y * H - 18);
                g.lineTo(x * W, y * H + 18);
                g.stroke();
            }
            // Tick ruler near the floor line.
            g.strokeStyle = "rgba(20, 30, 80, 0.45)";
            const ry = H * 0.83;
            for (let x = W * 0.1, i = 0; x < W * 0.9; x += W * 0.04, i++) {
                g.beginPath();
                g.moveTo(x, ry);
                g.lineTo(x, ry + (i % 5 === 0 ? 16 : 7));
                g.stroke();
            }
            // Vertical ruler on the right.
            const rx = W * 0.665;
            g.beginPath();
            g.moveTo(rx, H * 0.02);
            g.lineTo(rx, H * 0.24);
            g.stroke();
            for (let y = H * 0.04; y < H * 0.24; y += H * 0.03) {
                g.beginPath();
                g.moveTo(rx - 5, y);
                g.lineTo(rx + 5, y);
                g.stroke();
            }
        }
    }

    // Numbered markers on two rig nodes.
    Repeater {
        model: [[0.36, 0.33, "1"], [0.655, 0.505, "2"]]
        delegate: Rectangle {
            required property var modelData
            x: backdrop.width * modelData[0]
            y: backdrop.height * modelData[1]
            width: 16
            height: 16
            radius: 8
            color: backdrop.ink
            Text {
                anchors.centerIn: parent
                text: parent.modelData[2]
                font.family: "IBM Plex Sans"
                font.pixelSize: 10
                font.weight: Font.Bold
                color: "#ffffff"
            }
        }
    }

    // Chevron stream and dot-matrix filler.
    Text {
        x: backdrop.width * 0.53
        y: backdrop.height * 0.52
        text: "›››››\n ››››››››\n›››"
        font.family: "IBM Plex Mono"
        font.pixelSize: 13
        lineHeight: 0.9
        color: "#7d8aa8"
        opacity: 0.8
    }
    Text {
        x: backdrop.width * 0.5
        y: backdrop.height * 0.875
        text: "* * * * *  ·  6 1 5 2  ·  * * *"
        font.family: "IBM Plex Mono"
        font.pixelSize: 11
        color: "#7d8aa8"
    }

    }

    // Scattered capitals: A N N O  D O M I N I.
    Item {
        anchors.fill: parent
        opacity: backdrop.loud

        Repeater {
            // [letter, x, y, size, colour, mirrored, opacity]
            model: [
                ["A", 0.115, 0.17, 150, "ink", false, 1.0],
                ["N", 0.165, 0.42, 92, "ghost", false, 0.85],
                ["N", 0.04, 0.66, 104, "ink", false, 1.0],
                ["O", 0.19, 0.74, 84, "ink", false, 0.95],
                ["D", 0.42, 0.05, 76, "star", false, 0.9],
                ["O", 0.655, 0.03, 96, "star", false, 1.0],
                ["M", 0.875, 0.20, 120, "ghost", false, 0.9],
                ["I", 0.765, 0.47, 110, "blue", false, 1.0],
                ["N", 0.935, 0.60, 170, "ink", true, 1.0],
                ["I", 0.80, 0.76, 84, "ink", false, 0.95]
            ]
            delegate: Text {
                required property var modelData
                x: backdrop.width * modelData[1]
                y: backdrop.height * modelData[2]
                text: modelData[0]
                font.family: "Bodoni Moda"
                font.pixelSize: modelData[3]
                color: ({ ink: backdrop.ink, blue: backdrop.blue, ghost: backdrop.ghost, star: "#b6c1da" })[modelData[4]]
                opacity: modelData[6]
                transform: Scale {
                    origin.x: 40
                    xScale: modelData[5] ? -1 : 1
                }
            }
        }
    }
}
