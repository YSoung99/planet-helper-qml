import QtQuick

// Glass pill chip: optional dim key, value text, tone (""|"ok"|"warn"|"meso"|"mute").
Rectangle {
    id: chip
    property string key: ""
    property string text: ""
    property string tone: ""
    property bool tabular: true

    readonly property color toneColor: tone === "warn" ? "#ffb066"
        : tone === "meso" ? "#ffd36a" : tone === "ok" ? "#c6f36a"
        : tone === "mute" ? "#aab1b9" : "#f4f6f8"

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 20
    radius: height / 2
    color: tone === "warn" ? Qt.rgba(60/255, 34/255, 14/255, 0.85) : Qt.rgba(20/255, 22/255, 25/255, 0.82)
    border.width: 1
    border.color: tone === "warn" ? Qt.rgba(1, 176/255, 102/255, 0.45)
        : tone === "ok" ? Qt.rgba(198/255, 243/255, 106/255, 0.35) : Qt.rgba(1, 1, 1, 0.14)

    // top highlight line, like the mockup's inset 0 1px 0 rgba(255,255,255,.08)
    Rectangle {
        x: chip.height / 2; y: 1; width: chip.width - chip.height; height: 1
        color: Qt.rgba(1, 1, 1, 0.08)
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: chip.key !== ""
            text: chip.key
            color: "#aab1b9"
            font.pixelSize: 10
            font.weight: Font.Medium
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: chip.text
            color: chip.toneColor
            font.pixelSize: 10
            font.weight: Font.DemiBold
            font.features: ({ "tnum": 1 })
        }
    }
}
