import QtQuick

// Tick ruler: tick i is lit when i/ticks*100 <= progress; white knob with a lime halo at progress.
Item {
    id: ruler
    property real progress: 0
    property int ticks: 30
    implicitHeight: 16

    Repeater {
        model: ruler.ticks + 1
        Rectangle {
            readonly property bool major: index % 5 === 0
            readonly property bool lit: index / ruler.ticks * 100 <= ruler.progress
            x: index * (ruler.width - 1.5) / ruler.ticks
            width: 1.5
            height: major ? 11 : 7
            y: ruler.height - height - 2
            radius: 0.75
            color: lit ? "#c6f36a" : Qt.rgba(1, 1, 1, major ? 0.32 : 0.18)
        }
    }
    Rectangle {
        id: halo
        width: 14; height: 14; radius: 7
        x: ruler.progress / 100 * (ruler.width - 1.5) - 6.25
        y: ruler.height - 16 + 1
        color: Qt.rgba(198/255, 243/255, 106/255, 0.35)
        Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: "white" }
    }
}
