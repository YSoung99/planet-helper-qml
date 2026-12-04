import QtQuick

// One-pass priority fit, same rule as liquid_glass.ChipRowLayout: when the row is too narrow the
// lowest-priority chips fold into a "+N" pill. Chips are never clipped.
// chips: [{key, text, tone, priority, show}]  (lower priority number is kept first)
Item {
    id: row
    property var chips: []
    property int gap: 6
    implicitHeight: 26
    height: 26

    property var widths: ({})
    property int rev: 0

    readonly property var plan: {
        rev; chips; width;
        const vis = [];
        for (let i = 0; i < chips.length; ++i)
            if (chips[i].show) vis.push(i);
        const w = i => widths[i] || 0;
        const span = list => list.reduce((s, i) => s + w(i), 0) + gap * Math.max(0, list.length - 1);
        if (span(vis) <= width) return { shown: vis, folded: 0 };
        const ranked = vis.slice().sort((a, b) => chips[a].priority - chips[b].priority);
        for (let keep = ranked.length - 1; keep >= 0; --keep) {
            const kept = ranked.slice(0, keep);
            const pill = widths[-1] || 0;
            if (span(kept) + (kept.length ? gap : 0) + pill <= width)
                return { shown: vis.filter(i => kept.indexOf(i) >= 0), folded: ranked.length - keep };
        }
        return { shown: [], folded: ranked.length };
    }

    // invisible measuring copies (implicit width only)
    Repeater {
        model: row.chips.length
        Chip {
            visible: false
            key: row.chips[index].key; text: row.chips[index].text; tone: row.chips[index].tone
            onImplicitWidthChanged: { row.widths[index] = implicitWidth; row.rev++; }
            Component.onCompleted: { row.widths[index] = implicitWidth; row.rev++; }
        }
    }
    Chip {
        id: probe
        visible: false
        text: "+" + row.plan.folded
        tone: "mute"
        onImplicitWidthChanged: { row.widths[-1] = implicitWidth; row.rev++; }
        Component.onCompleted: { row.widths[-1] = implicitWidth; row.rev++; }
    }

    Row {
        spacing: row.gap
        Repeater {
            model: row.chips.length
            Chip {
                visible: row.plan.shown.indexOf(index) >= 0
                key: row.chips[index].key; text: row.chips[index].text; tone: row.chips[index].tone
            }
        }
        Chip {
            visible: row.plan.folded > 0
            text: "+" + row.plan.folded
            tone: "mute"
        }
    }
}
