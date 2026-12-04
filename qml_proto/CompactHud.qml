import QtQuick
import QtQuick.Effects

// 320x166 compact HUD. Visual target: the dark-glass "A" mockup. Native Qt Quick, transparent window.
Window {
    id: win
    width: 320
    height: 166
    visible: true
    color: "transparent"
    title: "플래닛 도우미"
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint

    readonly property color fg: "#f4f6f8"
    readonly property color sub: "#aab1b9"
    readonly property color acc: "#c6f36a"
    readonly property color accInk: "#18210a"
    readonly property color eta: "#ffb066"
    readonly property color line: Qt.rgba(1, 1, 1, 0.08)

    // ---- glass shell
    Rectangle {
        id: shell
        anchors.fill: parent
        radius: 18
        color: Qt.rgba(10/255, 11/255, 14/255, 0.90)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)

        // soft blue glow behind the header
        Rectangle {
            x: 40; y: -40; width: 240; height: 90; radius: 45
            color: Qt.rgba(110/255, 150/255, 255/255, 0.20)
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 48 }
        }
        // diagonal sheen
        Rectangle {
            anchors.fill: parent; radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.05) }
                GradientStop { position: 0.4; color: Qt.rgba(1, 1, 1, 0) }
            }
        }
        // top inner highlight
        Rectangle {
            x: 18; y: 1; width: parent.width - 36; height: 1
            color: Qt.rgba(1, 1, 1, 0.14)
        }
    }

    // drag the borderless window by its empty areas
    DragHandler { onActiveChanged: if (active) win.startSystemMove() }

    // ---- header
    Rectangle { // glow under the running status pill
        visible: hud.running
        x: 12; y: 12; width: status.width - 4; height: status.height - 2; radius: height / 2
        color: Qt.rgba(198/255, 243/255, 106/255, 0.35)
        layer.enabled: hud.running
        layer.effect: MultiEffect { blurEnabled: true; blur: 0.5; blurMax: 16 }
    }
    Rectangle {
        id: status
        x: 10; y: 9
        height: 22
        width: statusRow.implicitWidth + 18
        radius: height / 2
        color: hud.running ? win.acc : Qt.rgba(1, 1, 1, 0.07)
        border.width: 1
        border.color: hud.running ? Qt.rgba(1, 1, 1, 0.3) : Qt.rgba(1, 1, 1, 0.10)
        Row {
            id: statusRow
            anchors.centerIn: parent
            spacing: 6
            Rectangle {
                width: 7; height: 7; radius: 3.5
                anchors.verticalCenter: parent.verticalCenter
                color: hud.running ? win.accInk : win.sub
            }
            Text {
                text: hud.statusText
                font.pointSize: 11.5; font.weight: Font.DemiBold
                color: hud.running ? win.accInk : win.fg
            }
        }
    }

    Rectangle {
        id: seg
        height: 24
        width: segRow.implicitWidth + 6
        x: closeBtn.x - 6 - width; y: 8
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.05)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
        Row {
            id: segRow
            x: 3; y: 3
            Repeater {
                model: ["고정", "상세", "설정"]
                Rectangle {
                    readonly property bool on: index === 0
                    width: segText.implicitWidth + 18; height: 18; radius: 9
                    gradient: Gradient {
                        GradientStop { position: 0; color: on ? Qt.rgba(198/255, 243/255, 106/255, 0.32) : "transparent" }
                        GradientStop { position: 1; color: on ? Qt.rgba(198/255, 243/255, 106/255, 0.16) : "transparent" }
                    }
                    Text {
                        id: segText
                        anchors.centerIn: parent
                        text: modelData
                        font.pointSize: 10.5; font.weight: Font.DemiBold
                        color: parent.on ? "#e7ffc0" : win.sub
                    }
                }
            }
        }
    }

    Rectangle {
        id: closeBtn
        x: win.width - 10 - width; y: 9
        width: 22; height: 22; radius: 11
        color: closeMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.05)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
        Repeater {
            model: [45, -45]
            Rectangle {
                anchors.centerIn: parent
                width: 9; height: 1.6; radius: 0.8
                rotation: modelData
                color: win.sub
            }
        }
        MouseArea {
            id: closeMouse
            anchors.fill: parent; hoverEnabled: true
            onClicked: Qt.quit()
        }
    }

    // ---- metrics card with soft shadow
    Item {
        id: card
        x: 10; y: 36
        width: win.width - 20; height: 72

        Rectangle { // soft drop shadow: blurred dark copy of the card
            x: 2; y: 5; width: parent.width - 4; height: parent.height - 2; radius: 14
            color: Qt.rgba(0, 0, 0, 0.55)
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.6; blurMax: 16 }
        }
        Rectangle {
            id: cardBg
            anchors.fill: parent
            radius: 14
            gradient: Gradient {
                GradientStop { position: 0; color: "#1c1f23" }
                GradientStop { position: 1; color: "#121417" }
            }
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.09)
        }
        Rectangle { // inner top highlight
            x: 14; y: 1; width: parent.width - 28; height: 1
            color: Qt.rgba(1, 1, 1, 0.07)
        }

        // left cell
        Text {
            x: 14; y: 7
            text: "분당 평균"
            color: win.sub; font.pointSize: 10.5
        }
        Item {
            x: 14; y: 19; width: 132; height: 28
            Text {
                id: avgText
                text: hud.average
                font.pixelSize: text.length > 10 ? 19 : 22; font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
                color: win.fg
                width: parent.width
                height: parent.height
                verticalAlignment: Text.AlignVCenter
            }
            Text {
                id: unit
                visible: hud.averageReady
                x: avgText.contentWidth + 3
                y: avgText.height - height - 4
                text: "/분"; color: win.sub
                font.pixelSize: 11; font.weight: Font.Medium
            }
        }

        Rectangle { x: 148; y: 10; width: 1; height: 38; color: win.line }

        // right cell
        Row {
            x: 160; y: 6; spacing: 6
            Text { text: "최근 6분"; color: win.sub; font.pointSize: 10.5; anchors.verticalCenter: parent.verticalCenter }
            Rectangle {
                visible: hud.deltaText !== ""
                height: 15; width: deltaTxt.implicitWidth + 12; radius: 7.5
                color: hud.deltaDown ? Qt.rgba(1, 110/255, 80/255, 0.16) : Qt.rgba(198/255, 243/255, 106/255, 0.16)
                Text {
                    id: deltaTxt
                    anchors.centerIn: parent
                    text: hud.deltaText
                    font.pixelSize: 10; font.weight: Font.Bold
                    font.features: ({ "tnum": 1 })
                    color: hud.deltaDown ? "#ff8a6a" : win.acc
                }
            }
        }
        Text {
            x: 160; y: 19; width: 128; height: 28
            verticalAlignment: Text.AlignVCenter
            text: hud.recentSix
            font.pixelSize: text.length > 10 ? 19 : 22; font.weight: Font.DemiBold
            font.features: ({ "tnum": 1 })
            color: hud.recentSix === "—" ? Qt.rgba(1, 1, 1, 0.5) : win.fg
        }

        // ruler row
        Rectangle { x: 14; y: 51; width: parent.width - 28; height: 1; color: win.line }
        Text {
            id: lvText
            x: 14; y: 54; height: 16
            verticalAlignment: Text.AlignVCenter
            text: hud.level; color: win.fg
            font.pointSize: 10.5; font.weight: Font.Bold
        }
        LevelRuler {
            x: lvText.x + lvText.implicitWidth + 8; y: 54; height: 16
            width: etaText.x - 8 - x
            progress: hud.progress
        }
        Text {
            id: etaText
            x: parent.width - 14 - implicitWidth; y: 54; height: 16
            verticalAlignment: Text.AlignVCenter
            text: hud.eta; color: win.eta
            font.pixelSize: 10; font.weight: Font.DemiBold
        }
    }

    // ---- chip row (priority fold into +N)
    ChipRow {
        x: 10; y: 112
        width: win.width - 20
        chips: [
            { key: "사냥", text: hud.huntTime, tone: "", priority: 3, show: true },
            { key: "", text: hud.mesoChip, tone: hud.mesoTone, priority: 6, show: true },
            { key: "", text: hud.potionChip, tone: "warn", priority: 2, show: hud.potionChip !== "" },
            { key: "", text: hud.goalChip, tone: "", priority: 4, show: hud.goalChip !== "" },
            { key: "", text: hud.buffChip, tone: "warn", priority: 1, show: hud.buffChip !== "" },
            { key: "", text: hud.mapChip, tone: "ok", priority: 5, show: hud.mapChip !== "" }
        ]
    }

    // ---- footer pills
    Row {
        x: 10; y: 134; spacing: 4
        PillButton { label: hud.running ? "측정 정지" : "측정 시작"; primary: true; onClicked: hud.toggleRunning() }
        PillButton { label: "새 측정" }
        PillButton { label: "최근 5분 포함"; dim: true }
    }
    PillButton {
        x: win.width - 10 - width; y: 134
        label: "연타 켜기"; dim: true
    }
}
