import QtQuick

// Mockup .ticks: 14px high, ticks 1.5px (8px, major every 5th 13px), lit up to progress,
// white 10px knob with a 3px lime halo. Static: no animation.
Item {
    id: ruler
    property real progress: 0
    property bool known: true
    property int ticks: 30
    implicitHeight: 14
    height: 14

    Repeater {
        model: ruler.ticks + 1
        Rectangle {
            readonly property bool major: index % 5 === 0
            readonly property bool lit: ruler.known && index / ruler.ticks * 100 <= ruler.progress
            x: index * (ruler.width - 1.5) / ruler.ticks
            width: 1.5
            height: major ? 13 : 8
            y: ruler.height - height
            radius: 1
            color: lit ? hud.skin.accent : hud.preferences.resolvedTheme === "light"
                         ? Qt.rgba(0.15, 0.22, 0.32, major ? 0.45 : 0.27)
                         : Qt.rgba(1, 1, 1, major ? 0.32 : 0.18)
        }
    }
    Rectangle { // halo (box-shadow 0 0 0 3px)
        visible: ruler.known
        width: 16; height: 16; radius: 8
        x: ruler.progress / 100 * ruler.width - 8
        y: -3 - 3
        color: Qt.rgba(198/255, 243/255, 106/255, 0.35)
        Rectangle { anchors.centerIn: parent; width: 10; height: 10; radius: 5; color: "white" }
    }
}
