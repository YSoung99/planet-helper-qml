from pathlib import Path
import re

from PIL import Image
from PyInstaller.utils.hooks import collect_data_files, collect_submodules

qml = Path(SPECPATH)
source = qml.parent
version = re.search(r"^APP_VERSION = '([0-9.]+)'$", (source / 'tracker.py').read_text(), re.M)[1]
display_name = '플래닛 도우미 QML 시험판'
icon = Path(workpath) / 'PlanetHelperQML.icns'
with Image.open(source / 'planet-helper-icon.png') as image:
    image.save(icon)

data = collect_data_files('rapidocr', excludes=['models/**'])
data += [(str(path), '.') for path in sorted(qml.glob('*.qml'))]
data += [(str(source / name), '.') for name in ('exp_table.json', 'planet-helper-icon.png', 'mac_update_swap.sh')]
data += [(str(source / 'models'), 'models')]
binaries = [(str(source / 'native' / 'KeyRepeatHelper'), 'native')]
if (source / '_planet_ocr.so').is_file():
    binaries.append((str(source / '_planet_ocr.so'), '.'))

analysis = Analysis(
    [str(qml / 'run_compact.py')],
    pathex=[str(source), str(qml)],
    binaries=binaries,
    datas=data,
    hiddenimports=collect_submodules('rapidocr') + [
        'window_capture', 'native_ocr', 'AppKit', 'Foundation', 'Quartz', 'ScreenCaptureKit', 'mss.darwin',
    ],
    excludes=[
        'tkinter', '_tkinter', 'pytest', 'matplotlib', 'torch', 'paddle', 'openvino', 'tensorflow', 'IPython',
        'linux_app', 'linux_capture', 'linux_key_repeat',
    ],
)
pyz = PYZ(analysis.pure)
exe = EXE(
    pyz, analysis.scripts, [], exclude_binaries=True, name='PlanetHelperQML',
    console=False, target_arch='arm64', strip=False, upx=False,
)
collection = COLLECT(exe, analysis.binaries, analysis.datas, name='PlanetHelperQML', strip=False, upx=False)
app = BUNDLE(
    collection,
    name=f'{display_name}.app',
    icon=str(icon),
    bundle_identifier='local.codex.planethelper.qmltrial',
    info_plist={
        'CFBundleDisplayName': display_name,
        'CFBundleName': display_name,
        'CFBundleShortVersionString': version,
        'CFBundleVersion': '4',
        'NSHighResolutionCapable': True,
        'LSMinimumSystemVersion': '14.0',
        'NSScreenCaptureUsageDescription': '메이플스토리 월드의 경험치 숫자를 읽어 사냥 기록을 계산합니다.',
        'NSInputMonitoringUsageDescription': '연타를 켜면 게임에서 키를 누르고 있는지 확인합니다.',
        'NSAccessibilityUsageDescription': '연타를 켜면 선택한 키 입력을 게임 창에 반복 전달합니다.',
    },
)
