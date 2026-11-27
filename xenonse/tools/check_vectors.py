# Fails when a compiled script of ours holds a vector constant (gsc-tool OP_GetVector).
#
# Why: the TU24 game decides whether a vector value lives in the bytecode or on its script heap by the byte just
# before the three numbers (0x822B7A30, value type 4): non-zero means bytecode, zero means heap, and freeing it then
# writes to the four bytes before. The shipped Bot Warfare scripts have 0x0F there; gsc-tool 1.4.10 (-s xb2) pads
# with zeros, so a vector constant in a script we compile is freed as heap memory when its value is dropped. That
# stopped the console's server at the first bot join with xenon.5 and xenon.6 (README, Fixes).
# Write vectors from variables instead (port_vec in the entry script).
#
# Usage: python -I check_vectors.py <gsc-tool.exe> <compiled .gscbin> [...]
import os, shutil, subprocess, sys, tempfile

tool, files = sys.argv[1], sys.argv[2:]
bad = 0
for f in files:
    work = tempfile.mkdtemp(prefix='chkvec-')
    try:
        os.makedirs(os.path.join(work, 'scripts'))
        name = os.path.basename(f)
        shutil.copy(f, os.path.join(work, 'scripts', name))
        subprocess.run([tool, '-m', 'disasm', '-g', 'iw5', '-s', 'xb2', 'scripts/' + name], cwd=work,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        asm = os.path.join(work, 'disassembled', 'iw5', name[:-len('.gscbin')] + '.gscasm')
        if not os.path.exists(asm):
            print('%s: not disassembled' % f)
            bad += 1
            continue
        lines = [l.strip() for l in open(asm, encoding='utf-8', errors='replace') if 'OP_GetVector' in l]
        print('%s: %d vector constant(s)%s' % (f, len(lines), (': ' + '; '.join(lines[:5])) if lines else ''))
        bad += len(lines)
    finally:
        shutil.rmtree(work, ignore_errors=True)
sys.exit(1 if bad else 0)
