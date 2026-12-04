import QtQuick
import QtQuick.Effects

// Glass pill button; primary = lime gradient, dim = muted text.
Rectangle {
    id: btn
    property string label: ""
    property bool primary: false
    property bool dim: false
    signal clicked()

    implicitWidth: txt.implicitWidth + 22
    implicitHeight: 24
    radius: height / 2
    border.width: 1
    border.color: primary ? Qt.rgba(1, 1, 1, 0.45) : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.26 : 0.16)
    gradient: Gradient {
        GradientStop { position: 0; color: btn.primary ? "#d9ff8a" : Qt.rgba(20/255, 22/255, 25/255, 0.78) }
        GradientStop { position: 1; color: btn.primary ? "#b6e75a" : Qt.rgba(20/255, 22/255, 25/255, 0.78) }
    }
    scale: mouse.pressed ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: 80 } }

    Rectangle { // lime glow under the primary button
        visible: btn.primary
        z: -1
        x: 2; y: 5; width: btn.width - 4; height: btn.height - 2; radius: height / 2
        color: Qt.rgba(160/255, 220/255, 60/255, 0.42)
        layer.enabled: btn.primary
        layer.effect: MultiEffect { blurEnabled: true; blur: 0.5; blurMax: 16 }
    }
    Rectangle {
        x: btn.height / 2; y: 1; width: btn.width - btn.height; height: 1
        color: Qt.rgba(1, 1, 1, btn.primary ? 0.6 : 0.12)
    }
    Text {
        id: txt
        anchors.centerIn: parent
        text: btn.label
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: btn.primary ? "#18210a" : btn.dim ? "#737a83" : "#f4f6f8"
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }
}
