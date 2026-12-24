#!/usr/bin/env python3
"""Ogni carattere scritto nel gioco e nel telefono deve esistere in tutti i font usati."""
import re, glob, sys
from fontTools.ttLib import TTFont
F = {f: set(TTFont(f).getBestCmap()) for f in glob.glob('assets/font/*.ttf')}
male = 0
for f in glob.glob('scripts/*.gd') + ['web/telefono.html', 'web/shell.html', 'web/js/telefono.js', 'ludoteca/scheda.json']:
    t = open(f, encoding='utf-8').read()
    if f.endswith('.gd'): t = '\n'.join(re.sub(r'(^|\s)#.*$', '', r) for r in t.split('\n'))
    if f.endswith('.js'): t = '\n'.join(re.sub(r'//.*$', '', r) for r in t.split('\n'))
    for c in sorted(set(t)):
        if ord(c) < 32: continue
        no = [n.split('/')[-1] for n, s in F.items() if ord(c) not in s]
        if no: male += 1; print(f, repr(c), hex(ord(c)), 'manca in', no)
print('caratteri mancanti:', male); sys.exit(male > 0)
