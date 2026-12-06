import os
import sys
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

os.environ.setdefault('QT_QPA_PLATFORM', 'offscreen')

ROOT = Path(__file__).resolve().parent.parent
QML_DIR = ROOT / 'qml_proto'
if str(QML_DIR) not in sys.path:
    sys.path.insert(0, str(QML_DIR))

from PySide6.QtCore import QElapsedTimer, QObject, QPointF, QUrl
from PySide6.QtQml import QQmlApplicationEngine
from PySide6.QtTest import QTest
from PySide6.QtWidgets import QApplication


def _find(root, name):
    return root.findChild(QObject, name)


class QmlHudStaleTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = QApplication.instance() or QApplication(['test'])
        from run_compact import HudModel

        cls.HudModel = HudModel

    def _load(self, *, compact=False):
        model = self.HudModel()
        model.set(
            running=True,
            average='6,410,001',
            recentSix='2,215',
            recentFull='22,155,120',
            recentProjected=True,
            minuteGain='6,200,000',
            threeMinuteAverage='6,300,000',
            totalExp='253,891,471',
            eta='1시간 14분',
            etaDetail='· 16:17쯤 · 시간당 5.00억',
        )
        engine = QQmlApplicationEngine()
        engine.rootContext().setContextProperty('hud', model)
        engine.rootContext().setContextProperty('variant', 'rail')
        engine.setInitialProperties({'compact': compact})
        engine.load(QUrl.fromLocalFile(str(QML_DIR / 'CompactHud.qml')))
        self.assertTrue(engine.rootObjects(), 'CompactHud.qml failed to load')
        win = engine.rootObjects()[0]
        return engine, win, model

    def test_compact_stale_labels_and_dimmed_color(self):
        engine, win, model = self._load(compact=True)
        try:
            avg_lbl = _find(win, 'compactAverageLabel')
            avg_val = _find(win, 'compactAverageValue')
            rec_lbl = _find(win, 'compactRecentLabel')
            rec_val = _find(win, 'compactRecentValue')
            eta_txt = _find(win, 'compactEta')
            self.assertIsNotNone(avg_lbl)
            self.assertEqual(avg_lbl.property('text'), '분당 평균')
            self.assertEqual(rec_lbl.property('text'), '6분 예상')
            self.assertEqual(eta_txt.property('text'), '1시간 14분')

            model.set(staleAge=12)
            self.assertEqual(avg_lbl.property('text'), '분당 평균 · 마지막 값')
            self.assertEqual(rec_lbl.property('text'), '6분 예상 · 마지막 값')
            self.assertEqual(eta_txt.property('text'), '1시간 14분 · 마지막')
            self.assertEqual(avg_val.property('color').name().lower(), model.DARK['sub'])
            self.assertEqual(rec_val.property('color').name().lower(), model.DARK['sub'])

            model.set(recentProjected=False, eta='—')
            self.assertEqual(rec_lbl.property('text'), '최근 6분 · 마지막 값')
            self.assertEqual(eta_txt.property('text'), '예상 보류')
        finally:
            del win, engine

    def test_footer_actions_stay_inside_hud_and_clear_mode_button(self):
        for compact, field, value, action_name in (
            (True, "recentAvailable", True, "compactRecent"),
            (False, "mesoPrompt", "분류 대기", "classifyMeso"),
        ):
            with self.subTest(compact=compact):
                engine, win, model = self._load(compact=compact)
                try:
                    model.set(**{field: value})
                    action = _find(win, action_name)
                    mode = _find(win, "displayMode")
                    self.assertTrue(action.isVisible())
                    action.parentItem().forceLayout()
                    self.app.processEvents()
                    action_end = action.mapToScene(QPointF(action.width(), action.height()))
                    mode_start = mode.mapToScene(QPointF())
                    self.assertLessEqual(action_end.x(), mode_start.x())
                    self.assertLessEqual(action_end.y(), win.height())
                finally:
                    del win, engine

    def test_detailed_footer_growth_keeps_window_on_screen(self):
        from run_compact import show_hud

        model = self.HudModel()
        args = SimpleNamespace(
            compact=False, demo=False, extra_chips=False, maxwidth=False,
            pos=None, running=False, seconds=0, shot=None, variant=None,
        )

        existing_windows = self.app.topLevelWindows()

        def exercise_visible_window():
            win = next(window for window in self.app.topLevelWindows()
                       if window not in existing_windows and window.isVisible())
            area = win.screen().availableGeometry()
            original_height = win.height()
            win.setPosition(area.left(), area.bottom() - original_height + 1)
            model.set(mesoPrompt="분류 대기")
            wait = QElapsedTimer()
            wait.start()
            while wait.elapsed() < 1000:
                if win.height() > original_height and win.y() + win.height() - 1 == area.bottom():
                    break
                QTest.qWait(10)
            self.assertGreater(win.height(), original_height)
            self.assertEqual(win.y() + win.height() - 1, area.bottom())
            win.close()
            return 0

        with patch.object(self.app, "exec", side_effect=exercise_visible_window):
            self.assertEqual(show_hud(self.app, model, args), 0)

    def test_detailed_stale_labels_and_detail_rows(self):
        engine, win, model = self._load(compact=False)
        try:
            avg = _find(win, 'detailedAverage')
            rec = _find(win, 'detailedRecent')
            eta = _find(win, 'detailedEta')
            eta_detail = _find(win, 'detailedEtaDetail')
            min_gain = _find(win, 'detailedMinuteGain')
            three_avg = _find(win, 'detailedThreeMinuteAverage')
            self.assertIsNotNone(min_gain)
            self.assertIsNotNone(three_avg)

            self.assertEqual(avg.property('label'), '누적 분당 평균')
            self.assertEqual(rec.property('label'), '6분 예상')
            self.assertEqual(min_gain.property('label'), '직전 1분 획득')
            self.assertEqual(three_avg.property('label'), '최근 3분 분당 평균')
            self.assertEqual(min_gain.property('ink').name().lower(), model.DARK['text'])

            self.assertEqual(eta.property('text'), '레벨업까지 1시간 14분')
            self.assertTrue(eta_detail.isVisible())
            self.assertEqual(eta_detail.property('text'), model.etaDetail)

            model.set(staleAge=9)
            self.assertFalse(eta_detail.isVisible())
            self.assertEqual(avg.property('label'), '분당 평균 · 마지막 값')
            self.assertEqual(rec.property('label'), '6분 예상 · 마지막 값')
            self.assertEqual(eta.property('text'), '1시간 14분 · 마지막 예상')
            self.assertEqual(min_gain.property('label'), '직전 1분 획득 · 마지막 값')
            self.assertEqual(three_avg.property('label'), '최근 3분 분당 평균 · 마지막 값')
            self.assertEqual(avg.property('ink').name().lower(), model.DARK['sub'])
            self.assertEqual(rec.property('ink').name().lower(), model.DARK['sub'])
            self.assertEqual(min_gain.property('ink').name().lower(), model.DARK['sub'])
            self.assertEqual(three_avg.property('ink').name().lower(), model.DARK['sub'])

            model.set(eta='—')
            self.assertEqual(eta.property('text'), '레벨업 예상 보류')
        finally:
            del win, engine


class QmlLiveStatusTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.app = QApplication.instance() or QApplication(['test'])

    def setUp(self):
        import tracker
        from live_hud import LiveHud
        from run_compact import HudModel

        data_dir = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.enterContext(patch.dict(os.environ))
        self.enterContext(patch.object(tracker, 'BASE', data_dir))
        self.model = HudModel()
        self.live = LiveHud(self.app, self.model, data_dir)
        self.c = self.live.controller
        self.c.timer.stop()
        self.addCleanup(self.live.dispose)
        self.addCleanup(setattr, self.c, 'running', False)

    def test_idle_meso_and_potion_are_independent_of_exp(self):
        self.assertIsNone(self.c.session.last)
        self.c.idle_meso = (None, None, None, 12_345_678)
        self.c._refresh_compact_chips(100, '메소 잔액')
        self.c.potion_chip.setText('⚠ 엘릭서 2분')
        self.c.potion_chip.show()
        self.c.session.potions.observe('HP 물약', 12)
        self.c.session.potions.observe('MP 물약', 54)
        self.live.sync()

        self.assertEqual(self.model.observedExp, '')
        self.assertEqual(self.model.mesoChip, '메소 12,345,678')
        self.assertEqual(self.model.potionChip, '⚠ 엘릭서 2분')
        self.assertEqual([(item['name'], item['count']) for item in self.model.potionCards],
                         [('HP 물약', '12'), ('MP 물약', '54')])

    def test_six_minute_projection_and_save_warning_during_a_gap(self):
        self.c.running = True
        session = self.c.session
        session.started = 10
        session.last = (30_000_000, 6.4)
        session.samples.append((353, 30_000_000))
        self.c._six_projected = True
        self.c.compact_average.setText('6,000,000')
        self.c.six_heading.setText('6분 예상 · 5/6분')
        self.c.recent_six.setText('12.45억')
        self.c.recent_six.setToolTip('1,245,678,901 EXP · 사냥 5분 기준 예상치')
        with patch.object(self.c, '_monotonic', return_value=354):
            self.live.sync()
        self.assertTrue(self.model.recentProjected)
        self.assertIn('1,245,678,901 EXP', self.model.recentTip)

        self.c._six_projected = False
        self.c.compact_average.setText('인식 지연')
        self.c.six_heading.setText('최근 6분 획득')
        self.c.recent_six.setText('14.00억')
        self.c.save_warning = '자동 저장 실패 · CSV로 별도 보관'
        self.c.status.set('게임 창 캡처 실패 · 화면 기록 권한 확인')
        with patch.object(self.c, '_monotonic', return_value=365):
            self.live.sync()

        self.assertEqual(self.model.recentHeading, '6분 예상 · 5/6분')
        self.assertEqual(self.model.recentFull, '12.45억')
        self.assertEqual(self.model.average, '6,000,000')
        self.assertTrue(self.model.recentProjected)
        self.assertEqual(self.model.statusText, self.c.save_warning)
        self.assertEqual(self.model.statusTone, 'warn')
        self.assertIn('기록 공백 0:12', self.model.statusDetail)
        self.assertIn('화면 기록 권한', self.model.statusDetail)

        session.last_gap = (353, 373)
        session.samples.append((373, 30_000_000))
        self.c.compact_average.setText('6,100,000')
        self.c.six_badge.setText('▲ 12%')
        with patch.object(self.c, '_monotonic', return_value=373):
            self.live.sync()
        self.assertEqual(self.model.staleAge, 0)
        self.assertEqual(self.model.recentHeading, '6분 참고 · 공백 포함')
        self.assertEqual(self.model.recentFull, '14.00억')
        self.assertEqual(self.model.average, '6,100,000')
        self.assertEqual(self.model.deltaText, '')
        self.assertIn('참고값', self.model.recentTip)

        session.samples.append((734, 30_000_000))
        with patch.object(self.c, '_monotonic', return_value=734):
            self.live.sync()
        self.assertEqual(self.model.recentHeading, '최근 6분 획득')

    def test_eta_reacts_to_recent_pace_and_marks_cumulative_fallback(self):
        session = self.c.session
        session.rate_anchor = (0, 0)
        session.total = 147_000_000
        session.last = (57_000_000, 38.78)
        for stamp in range(0, 211, 5):
            exp = stamp * 400_000 if stamp <= 120 else 48_000_000 + (stamp - 120) * 100_000
            session.samples.append((stamp, exp))
        eta, detail = self.live.level_forecast(session, 210, 0)
        self.assertEqual(eta, '15분')
        self.assertIn('최근 90초 기준', detail)

        session.samples.extend((stamp, 57_000_000) for stamp in range(215, 301, 5))
        eta, detail = self.live.level_forecast(session, 300, 0)
        self.assertEqual((eta, detail), ('—', '최근 구간 EXP 증가 없음'))

        session.samples.append((320, 58_000_000))
        session.last = (58_000_000, 39.46)
        eta, detail = self.live.level_forecast(session, 320, 0)
        self.assertNotEqual(eta, '—')
        self.assertIn('누적 기준', detail)


if __name__ == '__main__':
    unittest.main()
