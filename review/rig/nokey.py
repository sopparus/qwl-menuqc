"""nokey.py: fields the menu asks for that weren't there (rig/nokey/*.txt), each with who asks and what the object had; those the server's code never names at all come first."""
import pathlib, re, collections, sys
Q = pathlib.Path.home()/'qwl-menuqc'; api = '\n'.join(p.read_text(errors='replace') for p in (Q/'brain/backend/api/app').rglob('*.py')); rows = collections.defaultdict(set)
for f in (Q/'review/rig/nokey').glob('*.txt'):
    for l in f.read_text().split('\n'):
        if l.count('\t') == 2: k, who, has = l.split('\t'); rows[(k, who.split(' < ')[0] if who else '?')].add(has)
def known(k): return re.search(r'["\']' + re.escape(k) + r'["\']|\b' + re.escape(k) + r'\s*[:=]', api) is not None
for (k, who), has in sorted(rows.items(), key=lambda x: (known(x[0][0]), x[0][1])):
    print(f"{'  ' if known(k) else '!!'} {k:22} {who:18} {len(has)} | {sorted(has, key=len)[0][:int(sys.argv[1]) if len(sys.argv) > 1 else 190]}")
