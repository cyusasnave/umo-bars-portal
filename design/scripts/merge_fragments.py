"""Merge lib/core/l10n/arb/fragments into app_<locale>.arb.

- <flow>_<locale>.json: flat maps; new keys are added, existing keys are REPLACED (reported).
- <flow>_remove.json: a JSON list of keys to delete from all three ARBs (with their @metadata).
Usage: python3 merge_fragments.py <repo root> [--dry-run]
"""
import json
import pathlib
import sys
from collections import OrderedDict

root = pathlib.Path(sys.argv[1])
dry = '--dry-run' in sys.argv
arb_dir = root / 'lib/core/l10n/arb'
frag_dir = arb_dir / 'fragments'
locales = ['en', 'fr', 'rw']
arbs = {loc: json.loads((arb_dir / f'app_{loc}.arb').read_text(), object_pairs_hook=OrderedDict) for loc in locales}
problems, changed = [], []
added = {loc: 0 for loc in locales}

for path in sorted(frag_dir.glob('*_remove.json')):
    for key in json.loads(path.read_text()):
        for loc in locales:
            arbs[loc].pop(key, None)
            arbs[loc].pop('@' + key, None)
        print('removed', key)

flows = sorted({p.name.rsplit('_', 1)[0] for p in frag_dir.glob('*_en.json')})
for flow in flows:
    en_frag = json.loads((frag_dir / f'{flow}_en.json').read_text(), object_pairs_hook=OrderedDict)
    en_keys = [k for k in en_frag if not k.startswith('@')]
    for loc in locales:
        path = frag_dir / f'{flow}_{loc}.json'
        if not path.exists():
            problems.append(f'missing fragment {path.name}')
            continue
        frag = json.loads(path.read_text(), object_pairs_hook=OrderedDict)
        if loc != 'en':
            missing = [k for k in en_keys if k not in frag]
            if missing:
                problems.append(f'{path.name}: missing {missing}')
        target = arbs[loc]
        for key, value in frag.items():
            if key.startswith('@') and loc != 'en':
                continue
            if key in target:
                if target[key] != value:
                    changed.append(f'{loc}:{key}')
                    target[key] = value
                continue
            target[key] = value
            if not key.startswith('@'):
                added[loc] += 1

print('flows:', flows)
print('added:', added)
print('changed:', changed)
for p in problems:
    print('PROBLEM:', p)
if not dry:
    for loc in locales:
        (arb_dir / f'app_{loc}.arb').write_text(json.dumps(arbs[loc], ensure_ascii=False, indent=2) + '\n')
    print('written')
