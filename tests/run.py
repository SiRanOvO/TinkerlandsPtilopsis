"""Run the shipped package and a separate probe on an inactive desktop."""
import argparse
import json
import os
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED
from pathlib import Path
import sys
from active_audio import muted_audio

PROJECT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(PROJECT.parent / 'SiRanLib'))
from diagnose import native, run
sys.path.insert(0, str(PROJECT))
from build import ARCHIVE_PREFIX, PREFIX, KEY
from siranlib import script_record


def other_id(source, destination):
    # Negative control: only the comparison input inside a temporary QA package
    # differs by one digit. Do not alter Steam, the game or the release ZIP.
    with ZipFile(source) as original, ZipFile(destination, 'w', ZIP_DEFLATED) as out:
        out.comment = original.comment
        for member in original.namelist():
            data = original.read(member)
            if member == f'scripts/{KEY}.json':
                row = json.loads(data)
                code = row['code'].replace('#$#', ',').replace('%$%', '"')
                anchor = 'var _key=string(_id);'
                assert code.count(anchor) == 1
                change = '_key=string_copy(_key,1,16)+(string_char_at(_key,17)=="0" ? "1" : "0");'
                data = json.dumps(script_record(KEY, row['id'], code.replace(anchor, anchor+change))).encode()
            out.writestr(member, data, compress_type=original.getinfo(member).compress_type)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('case', choices=('field', 'travel', 'workbench', 'token', 'locale', 'boundaries', 'art_probe',
                                         'support', 'orders', 'recovery', 'identity', 'identity_other', 'speech', 'voice', 'range',
                                         'bond', 'levels', 'tastes', 'skills', 'asides', 'jei', 'materials', 'backup', 'mix', 'combat', 'company', 'bookmark', 'presents'))
    parser.add_argument('output', type=Path)
    parser.add_argument('--package', type=Path, required=True)
    parser.add_argument('--world', type=Path, required=True)
    parser.add_argument('--player', type=Path, required=True)
    parser.add_argument('--installed', action='store_true')
    args = parser.parse_args()
    if args.case == 'jei' and not args.installed:
        parser.error('The JEI inventory check requires --installed')
    packages = [args.package]
    if args.installed:
        packages.extend(sorted(path for path in (native.GAME / 'mods').glob('*.zip')
                               if not path.name.startswith((PREFIX + '_', ARCHIVE_PREFIX + '_'))))
    with muted_audio(native, args.case in ('voice', 'speech', 'travel', 'mix')):
        if args.case == 'identity_other':
            os.environ['PTILOPSIS_ACCOUNT_CASE'] = 'different'
            args.output.parent.mkdir(parents=True, exist_ok=True)
            with tempfile.TemporaryDirectory(dir=args.output.parent) as temp:
                packages[0] = Path(temp) / args.package.name
                other_id(args.package, packages[0])
                run(packages, args.output, PROJECT / 'tests/identity.gml', args.world, args.player)
        else:
            if args.case == 'identity':
                os.environ['PTILOPSIS_ACCOUNT_CASE'] = 'owner'
            if args.case == 'bond':
                os.environ['TC_FIVE_GIFTS'] = '1' if args.installed else '0'
            if args.case == 'materials':
                os.environ['TC_EXPECT_JEI'] = '1' if args.installed else '0'
            run(packages, args.output, PROJECT / 'tests' / (args.case + '.gml'),
                args.world, args.player, restart=args.case in ('field', 'token', 'support', 'voice', 'bond', 'backup', 'bookmark', 'presents'))


if __name__ == '__main__':
    main()
