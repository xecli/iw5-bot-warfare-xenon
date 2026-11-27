# Prints each script's size (bytecode, compressed data, script memory as CodXe counts it) and the mod.ff size and hash.
# Usage: python -I sizes.py <asset folder> <mod.ff>
import hashlib, os, struct, sys

root, ff = sys.argv[1], sys.argv[2]
total = under = 0
for d, _, fs in sorted(os.walk(root)):
    for f in sorted(fs):
        if not f.endswith('.gscbin'):
            continue
        p = os.path.join(d, f)
        raw = open(p, 'rb').read()
        comp, length, code = struct.unpack('<III', raw[4:16])
        mem = comp + ((code + 31) & ~31)
        name = os.path.relpath(p, root).replace(os.sep, '/')[:-7]
        total += mem
        if name.startswith('scripts/'):
            under += mem
        print('%-44s bytecode %6d  compressed %5d  script memory %6d' % (name, code, comp, mem))
print('script memory, all scripts: %d bytes (%.1f KB); under scripts/ (what CodXe counts against 393216): %d'
      % (total, total / 1024.0, under))
raw = open(ff, 'rb').read()
print('mod.ff: %d bytes, SHA-256 %s' % (len(raw), hashlib.sha256(raw).hexdigest()))
