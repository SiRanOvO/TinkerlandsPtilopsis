"""Load a previous summon item and its active companion with the new package."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'TinkerlandsQualityOfLife/tests'))
import run_isolated as native


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('old', 'new', 'world', 'player', 'output'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=False)
    probe = native.run_probe
    evidence = []

    def change_build(game, env, log, options):
        (game / 'legacy-recipe').touch()
        for package, stage in ((args.old, 'old'), (args.new, 'new')):
            target = game / 'mods' / package.name
            if stage == 'old' and package.name == 'TrailCompanion_1.0.0.zip':
                (game / 'old-bell').touch()
            if stage == 'old' and package.name == 'TrailCompanion_1.1.0.zip':
                (game / 'old-orders').touch()
            if stage == 'old' and package.name == 'Ptilopsis_Among_the_Clouds_1.2.0.zip':
                (game / 'orders-120').touch()
            if stage == 'new':
                (game / 'second-run').touch()
                shutil.copyfile(package, target)
                if args.old.name != args.new.name:
                    (game / 'mods' / args.old.name).unlink()
            record = log.with_name(stage + '.log')
            probe(game, env, record, options)
            body = record.read_text(encoding='utf-8', errors='replace')
            if f'Loaded mod <{package.name}>' not in body or 'QOLPROBE_DONE' not in body:
                raise RuntimeError('Incomplete upgrade stage ' + stage)
            evidence.append(dict(stage=stage, package=target.name,
                                 sha256=hashlib.sha256(target.read_bytes()).hexdigest(),
                                 checks=body.count('QOLPROBE_PASS ')))

    native.run_probe = change_build
    sys.argv = [sys.argv[0], str(ROOT / 'tests/field.gml'), str(args.old),
                '--world', str(args.world), '--player', str(args.player), '--native-voyage',
                '--language', '8', '--output-dir', str(args.output)]
    try:
        native.main()
    finally:
        native.run_probe = probe
    (args.output / 'result.json').write_text(json.dumps(evidence, indent=2), encoding='utf-8')


if __name__ == '__main__':
    main()
