"""Build Ptilopsis: Among the Clouds as a standalone Tinkerlands mod."""
import argparse
import base64
import json
from pathlib import Path
import subprocess
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import zlib

from siranlib import LANGUAGES, check_version, script_record, verify_package
from content import compile_content
from assets import voice

ROOT = Path(__file__).resolve().parent
VERSION = '1.0.0'
TITLE = '白面鸮·抚云间'
ARCHIVE_PREFIX = 'Ptilopsis_Among_the_Clouds'
SCRIPT_ID = 64530
CONFIG = json.loads((ROOT / 'siranlib.json').read_text(encoding='utf-8'))
PREFIX = CONFIG['prefix']
KEY = PREFIX + '@main'


def model_textures():
    # Sample the supplied art locally. Players only need the ZIP.
    reader = """
$ErrorActionPreference = 'Stop'
Add-Type -Path TrailTextures.cs,FieldGuide.cs,Seal.cs -ReferencedAssemblies System.Drawing,System.Core
[TrailTextures]::Export((Get-Location).Path)
[FieldGuide]::Export()
[Seal]::Export()
"""
    result = subprocess.run(
        ['powershell.exe', '-NoProfile', '-NonInteractive', '-Command', reader],
        cwd=ROOT / 'assets', capture_output=True, text=True
    )
    if result.returncode:
        raise RuntimeError(result.stderr)
    sprites = []
    for line in result.stdout.splitlines():
        key, width, height, ox, oy, count, pixels = line.split()
        raw = base64.b64decode(pixels, validate=True)
        if len(raw) != int(width) * int(height) * int(count) * 4:
            raise ValueError(f'Unexpected dimensions for {key}')
        packed = base64.b64encode(zlib.compress(raw, 9)).decode('ascii')
        sprites.append(f'{key}: TrailCompanion_Sprite({width}, {height}, {ox}, {oy}, {count}, "{packed}")')
    return '{\n' + ',\n'.join(sprites) + '\n}'


def build(destination):
    check_version(VERSION)
    names = ['widgets.gml', 'records.gml', 'panel.gml', 'items.gml', 'events.gml',
             'travel.gml', 'combat.gml', 'bond.gml', 'care.gml',
             'appearance.gml', 'effects.gml', 'voice.gml', 'settings.gml', 'speech.gml', 'skills.gml',
             'dialogue.gml', 'main.gml']
    content, registration = compile_content(ROOT, PREFIX, SCRIPT_ID)
    use_key = PREFIX + '_Ring'
    item_path = f'items/{PREFIX}@bell.json'
    item = json.loads(content[item_path])
    # Vanilla use_item applies potion multipliers whenever either bar is low,
    # even for a reusable tool. Healing belongs to the NPC, not the book.
    item.update(type='Usable', action=10, auto_swing=0, speed=100, damage=1,
                hp_recover=0, mp_recover=0,
                aim_range=1, actions_per_second=1, swing_arc=180, consume_duration=20,
                ingame_sprite=item['icon'], cs_onitemuse=use_key, consumable=0)
    content[item_path] = json.dumps(item, ensure_ascii=False).encode('utf-8')
    source = '\n'.join((ROOT / 'src' / n).read_text(encoding='utf-8') for n in names)
    entries = {lang: b'{}' for lang in LANGUAGES}
    entries.update(content)
    member = f'scripts/{KEY}.json'
    # Dialogue and chat use the same bilingual transcripts. Preserve the
    # doctor's title in names such as "Dr. Silence".
    lines = json.loads((ROOT / 'src/dialogue.json').read_text(encoding='utf-8'))
    for column, lang in enumerate(('EN', 'ZH')):
        words = {key: pair[column] for key, pair in lines['talk'].items()}
        title, owner = ('Doctor', 'ShuSiRan') if lang == 'EN' else ('博士', '术思染')
        for key in ('hello', 'greeting', 'hair', 'trust'):
            words['owner' + key.capitalize()] = words[key].replace('The Doctor', 'ShuSiRan').replace(
                'the Doctor', 'ShuSiRan').replace(title, owner)
        chat = {cue: [words[key] for key in keys] for cue, keys in lines['chat'].items()}
        chat.update({key: [text] for key, text in words.items() if key.startswith('aside')})
        # The HUD wraps sooner than the full NPC text box. Keep the phrase
        # "Command Line" and the entire Chinese instruction on one HUD line.
        split = ('via the Command Line.', '请使用命令行')[column]
        chat['onboard'] = [words['onboard'].replace(split, '\n' + split).replace(' \n', '\n')]
        for side, label in [('left', ('Left', '左侧')), ('right', ('Right', '右侧'))]:
            chat[side + 'Fire'] = [words['target'] + ' (' + label[column] + ')']
        localized = {'talk': words, 'chat': chat}
        literal = json.dumps(json.dumps(localized, ensure_ascii=False), ensure_ascii=False)
        source = source.replace('@LINES_' + lang + '@', literal)
    clips = voice.render()
    samples = base64.b64encode(zlib.compress(b''.join(clips), 9)).decode('ascii')
    source = source.replace('@VOICE_BANK@', samples).replace('@VOICE_RATE@', str(voice.RATE))
    source = source.replace('@VOICE_SIZES@', json.dumps([len(chunk) for chunk in clips]))
    code = registration + '\n' + source.replace('@TRAIL_SPRITES@', model_textures())
    entries[member] = json.dumps(script_record(KEY, SCRIPT_ID, code), ensure_ascii=False).encode('utf-8')
    destination.mkdir(parents=True, exist_ok=True)
    output = destination / f'{ARCHIVE_PREFIX}_{VERSION}.zip'
    with ZipFile(output, 'w') as archive:
        archive.comment = (f'{TITLE} {VERSION} | Ptilopsis: Among the Clouds\n'
                           '本模组的灵感原型来自《明日方舟》白面鸮「抚云间」。翻开信物，与她一同探岛。\n'
                           'Inspired by Ptilopsis in her Among the Clouds outfit from Arknights.').encode()
        for name, payload in entries.items():
            archive.writestr(ZipInfo(name), payload, compress_type=ZIP_DEFLATED)
    with ZipFile(output) as archive:
        verify_package(archive, {member: code})
    return output


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--out-dir', type=Path, default=ROOT)
    print(build(parser.parse_args().out_dir))
