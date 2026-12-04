"""Native Qt Quick (QML) compact HUD prototype with hard-coded sample data.

  python qml_proto/run_compact.py                  # show the window (default state)
  python qml_proto/run_compact.py --demo           # fake data every 250 ms
  python qml_proto/run_compact.py --demo --seconds 60
  python qml_proto/run_compact.py --shot out.png   # offscreen render at 2x, then exit
  python qml_proto/run_compact.py --variant rail   # icon-rail layout (380 px)
  flags: --running (static running state), --maxwidth (99,999,999), --extra-chips
"""
import argparse
import math
import os
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent


def parse():
    p = argparse.ArgumentParser()
    p.add_argument('--demo', action='store_true')
    p.add_argument('--shot')
    p.add_argument('--seconds', type=float, default=0)
    p.add_argument('--variant', choices=('a', 'rail'), default='a', help='a = header layout (340 px), rail = icon rail (380 px)')
    p.add_argument('--running', action='store_true', help='static running sample state (no updates)')
    p.add_argument('--maxwidth', action='store_true', help='show 99,999,999 in every big number')
    p.add_argument('--extra-chips', action='store_true', help='show map and buff chips (exercise +N overflow)')
    p.add_argument('--pos', default='40,60', help='window x,y when shown on screen')
    return p.parse_args()


args = parse()
if args.shot:
    os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')
    os.environ.setdefault('QT_SCALE_FACTOR', '2')

from PySide6.QtCore import Property, QObject, QTimer, QUrl, Signal, Slot
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtQuick import QQuickWindow


def _prop(name, kind):
    """Read/write property with a change signal (all HUD fields are display strings/numbers)."""
    return name, kind


class HudModel(QObject):
    changed = Signal()

    FIELDS = {
        'running': False, 'statusText': '측정 대기', 'average': '8,557,654', 'averageReady': True,
        'recentSix': '—', 'deltaText': '', 'deltaDown': False,
        'level': 'Lv.171', 'progress': 12.9, 'eta': '46분',
        'huntTime': '00:00', 'mesoChip': '메소 대기', 'mesoTone': '',
        'potionChip': '⚠ 엘릭서 8분', 'goalChip': '', 'buffChip': '', 'mapChip': '',
    }

    def __init__(self):
        super().__init__()
        self._v = dict(self.FIELDS)

    def _get(self, key):
        return self._v[key]

    def set(self, **kw):
        dirty = False
        for k, v in kw.items():
            if self._v[k] != v:
                self._v[k] = v
                dirty = True
        if dirty:
            self.changed.emit()

    @Slot()
    def toggleRunning(self):
        running = not self._v['running']
        self.set(running=running, statusText='측정 중' if running else '측정 대기')

    running = Property(bool, lambda s: s._get('running'), notify=changed)
    statusText = Property(str, lambda s: s._get('statusText'), notify=changed)
    average = Property(str, lambda s: s._get('average'), notify=changed)
    averageReady = Property(bool, lambda s: s._get('averageReady'), notify=changed)
    recentSix = Property(str, lambda s: s._get('recentSix'), notify=changed)
    deltaText = Property(str, lambda s: s._get('deltaText'), notify=changed)
    deltaDown = Property(bool, lambda s: s._get('deltaDown'), notify=changed)
    level = Property(str, lambda s: s._get('level'), notify=changed)
    progress = Property(float, lambda s: s._get('progress'), notify=changed)
    eta = Property(str, lambda s: s._get('eta'), notify=changed)
    huntTime = Property(str, lambda s: s._get('huntTime'), notify=changed)
    mesoChip = Property(str, lambda s: s._get('mesoChip'), notify=changed)
    mesoTone = Property(str, lambda s: s._get('mesoTone'), notify=changed)
    potionChip = Property(str, lambda s: s._get('potionChip'), notify=changed)
    goalChip = Property(str, lambda s: s._get('goalChip'), notify=changed)
    buffChip = Property(str, lambda s: s._get('buffChip'), notify=changed)
    mapChip = Property(str, lambda s: s._get('mapChip'), notify=changed)


def demo_tick(model, t):
    """Fake live numbers; t is seconds since start."""
    if not model.running or (args.maxwidth and t > 0):
        return
    avg = 8_557_654 + int(180_000 * math.sin(t / 3))
    six = 48_478_882 + int(900_000 * math.sin(t / 5))
    pct = 100 * (six - 51_500_000) / 51_500_000
    hunt = int(2237 + t)
    clock = f'{hunt // 3600}:{hunt % 3600 // 60:02d}:{hunt % 60:02d}' if hunt >= 3600 else f'{hunt // 60:02d}:{hunt % 60:02d}'
    progress = min(99.0, 12.9 + t * 0.02)
    model.set(
        average=f'{avg:,}', averageReady=True, recentSix=f'{six // 10000:,}',
        deltaText=f'{"▼" if pct < 0 else "▲"} {abs(pct):.0f}%', deltaDown=pct < 0,
        progress=progress, eta=f'{max(1, int(46 - t / 60))}분',
        huntTime=clock,
        mesoChip=f'+{629 + int(t) % 7}만/시', mesoTone='meso',
        potionChip='⚠ 엘릭서 9분',
    )


def main():
    app = QGuiApplication(sys.argv[:1])
    model = HudModel()
    if args.extra_chips:
        model.set(goalChip='목표 72%', buffChip='⚠ 버프 40초', mapChip='이 맵 +12%')
    engine = QQmlApplicationEngine()
    engine.rootContext().setContextProperty('hud', model)
    engine.rootContext().setContextProperty('variant', args.variant)
    engine.load(QUrl.fromLocalFile(str(HERE / 'CompactHud.qml')))
    if not engine.rootObjects():
        return 1
    win = engine.rootObjects()[0]
    if not args.shot:
        x, y = (int(v) for v in args.pos.split(','))
        win.setX(x)
        win.setY(y)
    if args.running or args.maxwidth:
        model.set(running=True, statusText='측정 중')
        demo_tick(model, 0)
    if args.maxwidth:
        model.set(average='99,999,999', recentSix='9,999')
    if args.demo:
        model.set(running=True, statusText='측정 중')
        clock = QTimer()
        elapsed = [0.0]

        def tick():
            elapsed[0] += 0.25
            demo_tick(model, elapsed[0])
        clock.timeout.connect(tick)
        clock.start(250)
        app._clock = clock
    if args.shot:
        def shoot():
            image = QQuickWindow.grabWindow(win)
            image.save(args.shot)
            print(f'saved {args.shot} {image.width()}x{image.height()} dpr={image.devicePixelRatio()}')
            app.quit()
        QTimer.singleShot(1500 if args.demo else 700, shoot)
    elif args.seconds:
        QTimer.singleShot(int(args.seconds * 1000), app.quit)
    code = app.exec()
    del win, engine  # tear QML down before the model, or bindings log null errors
    return code


if __name__ == '__main__':
    sys.exit(main())
