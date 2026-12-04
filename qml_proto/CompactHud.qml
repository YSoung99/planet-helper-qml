import QtQuick
import QtQuick.Effects

// Compact HUD, mockup "③ 간단 화면": variant A (340 wide, header) or rail (380 wide, icon rail).
// Native Qt Quick, transparent window.
Window {
    id: win
    readonly property bool rail: variant === "rail"
    width: rail ? 380 : 340
    height: rail ? 210 : 232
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

    // content origin / width: A starts under the header, rail starts right of the icon rail
    readonly property real cx: rail ? 64 : 10
    readonly property real cy: rail ? 10 : 46
    readonly property real cw: width - cx - 10

    // ---- glass shell (mockup .ph: radius 22, rgba(10,11,14,.80), 1px border, top highlight)
    Rectangle {
        id: shell
        anchors.fill: parent
        radius: 22
        color: Qt.rgba(10/255, 11/255, 14/255, 0.88)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
        Rectangle { // soft blue glow behind the header
            x: 50; y: -50; width: win.width - 100; height: 100; radius: 50
            color: Qt.rgba(110/255, 150/255, 255/255, 0.20)
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 1.0; blurMax: 48 }
        }
        Rectangle { // 135deg sheen
            anchors.fill: parent; radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.05) }
                GradientStop { position: 0.4; color: Qt.rgba(1, 1, 1, 0) }
            }
        }
        Rectangle { x: 22; y: 1; width: parent.width - 44; height: 1; color: Qt.rgba(1, 1, 1, 0.14) }
    }

    DragHandler { onActiveChanged: if (active) win.startSystemMove() }

    // ---- variant A header: status pill | segmented control | round close
    Item {
        id: header
        visible: !win.rail
        x: 12; y: 10; width: win.width - 24; height: 28

        Rectangle { // glow under the running pill
            visible: hud.running
            x: 2; y: 3; width: status.width - 4; height: status.height
            radius: height / 2
            color: Qt.rgba(198/255, 243/255, 106/255, 0.35)
            layer.enabled: hud.running
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.5; blurMax: 16 }
        }
        Rectangle {
            id: status
            anchors.verticalCenter: parent.verticalCenter
            height: 24
            width: statusRow.implicitWidth + 16
            radius: height / 2
            color: hud.running ? win.acc : Qt.rgba(1, 1, 1, 0.07)
            border.width: 1
            border.color: hud.running ? Qt.rgba(1, 1, 1, 0.3) : Qt.rgba(1, 1, 1, 0.10)
            Row {
                id: statusRow
                anchors.centerIn: parent
                spacing: 6
                Rectangle {
                    width: 6; height: 6; radius: 3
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
            id: closeBtn
            anchors.right: parent.right
            width: 28; height: 28; radius: 14
            color: closeMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.05)
            border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.10)
            RailIcon { anchors.centerIn: parent; size: 14; path1: "M6 6l12 12M18 6L6 18"; stroke: win.sub }
            MouseArea { id: closeMouse; anchors.fill: parent; hoverEnabled: true; onClicked: Qt.quit() }
        }
        Rectangle {
            id: seg
            anchors.right: closeBtn.left; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            height: 28
            width: segRow.implicitWidth + 8
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.05)
            border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.10)
            Row {
                id: segRow
                x: 4; y: 3
                Repeater {
                    model: ["고정", "상세", "설정"]
                    Rectangle {
                        readonly property bool on: index === 0
                        width: segText.implicitWidth + 22; height: 20; radius: 10
                        gradient: Gradient {
                            GradientStop { position: 0; color: on ? Qt.rgba(198/255, 243/255, 106/255, 0.32) : "transparent" }
                            GradientStop { position: 1; color: on ? Qt.rgba(198/255, 243/255, 106/255, 0.16) : "transparent" }
                        }
                        Text {
                            id: segText
                            anchors.centerIn: parent
                            text: modelData
                            font.pointSize: 11.5; font.weight: Font.DemiBold
                            color: parent.on ? "#e7ffc0" : win.sub
                        }
                    }
                }
            }
        }
    }

    // ---- variant rail: vertical icon rail (mockup .railbar)
    Rectangle {
        visible: win.rail
        x: 10; y: 10; width: 44; height: 190
        radius: 16
        color: "#0e1012"
        border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.10)
        Column {
            y: 8; width: parent.width; spacing: 6
            Repeater {
                model: [
                    { on: true, p1: "M12 17v5M8 3h8l-1 6 3 4H6l3-4z", p2: "" },
                    { on: false, p1: "M4 9h16M4 15h10", p2: "" },
                    { on: false, p1: "M5 4h11l3 3v13H5z", p2: "M9 11h6M9 15h6" },
                    { on: false, p1: "M15 12A3 3 0 1 0 9 12A3 3 0 1 0 15 12", p2: "M12 3v3M12 18v3M3 12h3M18 12h3M5.6 5.6l2.1 2.1M16.3 16.3l2.1 2.1M5.6 18.4l2.1-2.1M16.3 7.7l2.1-2.1" },
                    { on: false, p1: "M6 6l12 12M18 6L6 18", p2: "" }
                ]
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 30; height: 30; radius: 10
                    color: modelData.on ? win.acc : (iconMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent")
                    RailIcon {
                        anchors.centerIn: parent; size: 15
                        path1: modelData.p1; path2: modelData.p2
                        stroke: modelData.on ? win.accInk : win.sub
                    }
                    MouseArea {
                        id: iconMouse; anchors.fill: parent; hoverEnabled: true
                        onClicked: if (index === 4) Qt.quit()
                    }
                }
            }
        }
    }

    // ---- card: two-column strip + ruler
    Item {
        id: card
        x: win.cx; y: win.cy
        width: win.cw; height: 104

        Rectangle { // soft drop shadow
            x: 2; y: 5; width: parent.width - 4; height: parent.height - 2; radius: 16
            color: Qt.rgba(0, 0, 0, 0.55)
            layer.enabled: true
            layer.effect: MultiEffect { blurEnabled: true; blur: 0.6; blurMax: 16 }
        }
        Rectangle {
            anchors.fill: parent
            radius: 16
            gradient: Gradient {
                GradientStop { position: 0; color: "#1b1e22" }
                GradientStop { position: 1; color: "#141619" }
            }
            border.width: 1; border.color: win.line
        }
        Rectangle { x: 16; y: 1; width: parent.width - 32; height: 1; color: Qt.rgba(1, 1, 1, 0.05) }

        readonly property real half: (width - 28) / 2   // strip columns inside the 14px padding

        // left: 분당 평균
        Text { x: 16; y: 12; text: "분당 평균"; color: win.sub; font.pointSize: 11; height: 16; verticalAlignment: Text.AlignVCenter }
        FitText {
            x: 16; y: 32
            avail: card.half - 12
            text: hud.average
            color: win.fg
        }

        Rectangle { x: 14 + card.half; y: 12; width: 1; height: 48; color: win.line }

        // right: 최근 6분 [▼ 6%] + number in 만
        Row {
            x: 14 + card.half + 11; y: 12; spacing: 6
            height: 16
            Text { text: "최근 6분"; color: win.sub; font.pointSize: 11; anchors.verticalCenter: parent.verticalCenter }
            Rectangle {
                visible: hud.deltaText !== ""
                anchors.verticalCenter: parent.verticalCenter
                height: 16; width: deltaTxt.implicitWidth + 12; radius: 8
                color: hud.deltaDown ? Qt.rgba(1, 110/255, 80/255, 0.16) : Qt.rgba(198/255, 243/255, 106/255, 0.16)
                Text {
                    id: deltaTxt
                    anchors.centerIn: parent
                    text: hud.deltaText
                    font.pointSize: 10; font.weight: Font.Bold
                    font.features: ({ "tnum": 1 })
                    color: hud.deltaDown ? "#ff8a6a" : win.acc
                }
            }
        }
        FitText {
            id: recent
            x: 14 + card.half + 11; y: 32
            readonly property bool hasUnit: hud.recentSix !== "—"
            avail: card.half - 22 - (hasUnit ? 17 : 0)
            text: hud.recentSix
            color: hasUnit ? win.fg : Qt.rgba(1, 1, 1, 0.5)
        }
        Text {
            visible: recent.hasUnit
            x: recent.x + recent.used + 3
            y: recent.y + recent.height - height - 5
            text: "만"; color: win.sub
            font.pointSize: 12; font.weight: Font.Medium
        }

        // ruler: Lv | ticks | ETA, border-top, gap 10
        Rectangle { x: 14; y: 66; width: parent.width - 28; height: 1; color: win.line }
        Text {
            id: lvText
            x: 14; y: 77; height: 14
            verticalAlignment: Text.AlignVCenter
            text: hud.level; color: win.fg
            font.pointSize: 11.5; font.weight: Font.Bold
        }
        Text {
            id: etaText
            x: parent.width - 14 - implicitWidth; y: 77; height: 14
            verticalAlignment: Text.AlignVCenter
            text: hud.eta; color: win.eta
            font.pointSize: 11.5; font.weight: Font.DemiBold
        }
        LevelRuler {
            x: lvText.x + lvText.implicitWidth + 10; y: 77
            width: etaText.x - 10 - x
            progress: hud.progress
        }
    }

    // ---- chips row (priority fold into +N)
    ChipRow {
        x: win.cx; y: win.cy + 104 + 8
        width: win.cw
        chips: [
            { key: "사냥", text: hud.huntTime, tone: "", priority: 3, show: true },
            { key: "", text: hud.mesoChip, tone: hud.mesoTone, priority: 6, show: true },
            { key: "", text: hud.potionChip, tone: "warn", priority: 2, show: hud.potionChip !== "" },
            { key: "", text: hud.goalChip, tone: "", priority: 4, show: hud.goalChip !== "" },
            { key: "", text: hud.buffChip, tone: "warn", priority: 1, show: hud.buffChip !== "" },
            { key: "", text: hud.mapChip, tone: "ok", priority: 5, show: hud.mapChip !== "" }
        ]
    }

    // ---- footer: primary + 새 측정 only
    Row {
        x: win.cx; y: win.cy + 104 + 8 + 26 + 8; spacing: 6
        PillButton { label: hud.running ? "측정 정지" : "측정 시작"; primary: true; onClicked: hud.toggleRunning() }
        PillButton { label: "새 측정" }
    }
}
