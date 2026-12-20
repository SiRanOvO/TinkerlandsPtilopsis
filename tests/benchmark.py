"""Measure original ZIPs. --profile adds callback timers to a temporary copy only."""
import argparse
from collections import defaultdict
from hashlib import sha256
import json
import os
from pathlib import Path
import re
import statistics
import sys
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED
from active_audio import muted_audio

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT.parent / 'SiRanLib'))
from diagnose import run, native
from siranlib import script_record
sys.path.insert(0, str(ROOT.parent / 'TinkerlandsPointShop/tests'))
from run_session_performance import describe
sys.path.insert(0, str(ROOT))
from build import ARCHIVE_PREFIX, PREFIX

METRICS = ['update', 'actor', 'effects', 'gui', 'follow', 'assist', 'care', 'use', 'register']


def instrument(package, target):
    def measurement(name, call, returns=False):
        index = METRICS.index(name)
        result = 'var _result=' if returns else ''
        tail = 'return _result;' if returns else ''
        return f"""
    var _start=get_timer();
    {result}{call};
    var _us=get_timer()-_start;
    var _metrics=global.TCP.times;
    _metrics[{index}]+=_us;
    {tail}
"""

    def wrap_event(m):
        event, body = m.groups()
        key = 'update' if event == 'OnModUpdate' else 'gui'
        if 'TrailCompanion_Perform(' in body:
            key = 'effects'
        fn = 'TCP_Callback' + str(wrap_event.counter)
        wrap_event.counter += 1
        return f"function {fn}() {{{body}\n}}\n{event}(function() {{{measurement(key, fn+'()')}}});"

    wrap_event.counter = 0
    targets = dict(DrawActor='actor', Follow='follow', Assist='assist',
                   Care='care', Ring='use', Register='register')
    with ZipFile(package) as base, ZipFile(target, 'w', ZIP_DEFLATED) as zip_out:
        zip_out.comment = base.comment
        for entry in base.namelist():
            raw = base.read(entry)
            if entry.startswith('scripts/') and entry.endswith('.json'):
                row = json.loads(raw)
                code = row['code'].replace('#$#', ',').replace('%$%', '"')
                code = re.sub(r'^(OnMod(?:Update|DrawEnd|DrawGUIEnd))\(function\(\) \{(.*?)^\}\);',
                              wrap_event, code, flags=re.M | re.S)
                for fn, key in list(targets.items()):
                    name = 'TrailCompanion_' + fn
                    signature = re.search(r'^function '+name+r'\((.*?)\) \{', code, flags=re.M)
                    if signature is None:
                        continue
                    del targets[fn]
                    args = signature[1]
                    real = 'TCP_Real' + fn
                    code = code.replace(signature[0], f'function {real}({args}) {{', 1)
                    timer = measurement(key, real+'('+args+')', fn=='Ring')
                    code += f'\nfunction {name}({args}) {{{timer}}}\n'
                raw = json.dumps(script_record(row['key'], row['id'], code)).encode()
            zip_out.writestr(entry, raw, compress_type=base.getinfo(entry).compress_type)
    if wrap_event.counter != 6 or targets:
        raise ValueError(f'Check profiler coverage: {wrap_event.counter} events, missing {list(targets)}')


def summarize(folder, original, profile, cycles, interface=False, audio=False):
    report = json.loads((folder/'diagnosis.json').read_text(encoding='utf-8'))
    log, = folder.glob('*/start.log')
    lines = log.read_text(encoding='utf-8',errors='replace').splitlines()
    phases = [json.loads(line[8:]) for line in lines if line.startswith('TC_PERF ')]
    plan = [('absent', 300), ('call', 64), ('idle', 360), ('walk', 720), ('one', 360),
            ('blocked', 360), ('crowd', 360), ('care', 150), ('depart', 82)]
    plan += [('cycle', 164)] * cycles + [('rest', 360)]
    if interface:
        plan = [(name, 360) for name in ('field', 'dialogue', 'study', 'materials', 'training', 'return')]
    if [(p['name'], len(p['rows'])) for p in phases] != plan or report['issues']:
        raise ValueError('Incomplete scenario')
    if any(p['staged'] != 48 for p in phases if p['name'] in ('blocked', 'crowd')):
        raise ValueError('Missing staged mobs')
    if not interface and phases[-1]['edges'] != (2 * cycles if original else 0):
        raise ValueError('Unexpected count of summon/dismiss checks')
    grouped = defaultdict(list)
    for phase in phases:
        samples = phase['rows']
        grouped[phase['name']].extend(samples)
        if phase['name'] in ('call', 'depart', 'cycle'):
            grouped['ritual'].extend(r for r in samples if r[2])
    memory = report['runs'][0]['memory']
    offset = memory[-1]['seconds'] - phases[-1]['finish']/1e6
    mib = 1024**2
    for phase in phases:
        lo = offset + phase['start']/1e6
        hi = offset + phase['finish']/1e6
        samples = [r['private_bytes']/mib for r in memory if lo+.30 < r['seconds'] < hi-.25]
        phase.pop('rows')
        phase['private_mib'] = round(statistics.median(samples),2) if samples else None
    result = dict(source_sha256=sha256(original.read_bytes()).hexdigest() if original else None,
                  audio=audio,
                  profile=profile, build=report['steam_build'], cycles=cycles, phases=phases,
                  peak_working_mib=report['runs'][0]['peak_working_set_mib'],
                  peak_private_mib=round(max(r['private_bytes'] for r in memory)/mib,2),
                  startup=[line for line in lines if line.startswith(('TC_READY','TC_BOOT')) or "'Mod CS' took:" in line],
                  samples={})
    for name, rows in grouped.items():
        if not rows:
            continue
        whole = [r[0] for r in rows]
        stats = dict(n=len(rows), frame=describe(whole), to_gui=describe([r[1] for r in rows]),
                     over25=sum(t>25000 for t in whole), over50=sum(t>50000 for t in whole))
        if profile:
            stats['script']=describe([sum(row[3][:4])+row[3][7] for row in rows])
            stats['layers']={key:describe([row[3][i] for row in rows]) for i,key in enumerate(METRICS)}
        result['samples'][name]=stats
        print(name,len(rows),'frame p50/p95/p99',*(stats['frame'][k] for k in ('p50','p95','p99')),
              'over25',stats['over25'],'script mean/p95',stats.get('script',{}).get('mean'),stats.get('script',{}).get('p95'))
    if profile and result['samples'][plan[0][0]]['script']['mean'] == 0:
        raise ValueError('No callback samples')
    (folder/'timing.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    for field in ('world','player','output'):
        ap.add_argument('--'+field,type=Path,required=True)
    ap.add_argument('--package',type=Path)
    ap.add_argument('--profile',action='store_true')
    ap.add_argument('--audio',action='store_true',help='Enable audio playback with the isolated game master volume at zero')
    ap.add_argument('--interface',action='store_true',help='Time live conversations, the skills page and material previews')
    ap.add_argument('--alone',action='store_true',help='Omit the six daily mods in the isolated copy')
    ap.add_argument('--cycles',type=int,default=6)
    args=ap.parse_args()
    if (args.profile or args.interface) and not args.package:
        ap.error('profiling and interface measurements require a package')
    if args.cycles < 1:
        ap.error('at least one cycle is required')
    packages=[] if args.alone else [p for p in sorted((native.GAME/'mods').glob('*.zip'))
              if not p.name.startswith((PREFIX + '_', ARCHIVE_PREFIX + '_'))]
    os.environ['TC_PERF_CYCLES']=str(args.cycles)
    os.environ['TC_PERF_AUDIO']='1' if args.audio else '0'
    args.output.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=args.output.parent) as temp:
        if args.package:
            pack=args.package
            if args.profile:
                pack=Path(temp)/pack.name
                instrument(args.package,pack)
            packages.append(pack)
        script='ui_performance.gml' if args.interface else 'performance.gml'
        launch=native.launch_background_game
        if args.audio:
            native.launch_background_game=muted_audio(launch)
        try:
            run(packages,args.output,ROOT/'tests'/script,args.world,args.player)
        finally:
            native.launch_background_game=launch
    summarize(args.output,args.package,args.profile,0 if args.interface else args.cycles,args.interface,args.audio)


if __name__=='__main__':
    main()
