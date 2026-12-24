#!/usr/bin/env python3
"""Ricava la grafica del gioco dal modulo TTS già scomposto (cartella est/): plance e chip con i testi in italiano.
Uso: python3 tools/immagini.py <cartella est> <modulo inv.py>"""
import sys, os, re, json
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont, ImageFilter
Image.MAX_IMAGE_PIXELS = None
SRC = sys.argv[1]; SOLO = sys.argv[2:] 
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
A = R + '/assets/'
F = lambda n, d: ImageFont.truetype(f'{A}font/{n}.ttf', d)
dati = open(R + '/scripts/dati.gd', encoding='utf-8').read()

def salva(im, p, q=88):
    os.makedirs(os.path.dirname(A + p), exist_ok=True); im.save(A + p, quality=q, method=6)

def angoli(im, r):
    m = Image.new('L', (im.width * 2, im.height * 2), 0); ImageDraw.Draw(m).rounded_rectangle((6, 6, m.width - 7, m.height - 7), r * 2, fill=255); im = im.convert('RGBA'); im.putalpha(m.resize(im.size, Image.LANCZOS)); return im

def togli(im, box, cond, dil=5, rag=7):
    """cancella il testo in un riquadro (pixel che rispettano cond) ricostruendo lo sfondo"""
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im); reg = a[y0:y1, x0:x1].copy()
    m = cond(reg.astype(int)).astype(np.uint8) * 255
    m = cv2.dilate(m, np.ones((dil, dil), np.uint8))
    reg = cv2.inpaint(reg, m, rag, cv2.INPAINT_TELEA)
    a[y0:y1, x0:x1] = reg
    return Image.fromarray(a)

def scrivi(D, xy, t, font, dim, larg, col, anc='mm', ombra=None):
    f = F(font, dim)
    while D.textlength(t, font=f) > larg and dim > 6:
        dim -= 1; f = F(font, dim)
    if ombra: D.text((xy[0] + 2, xy[1] + 2), t, font=f, fill=ombra, anchor=anc)
    D.text(xy, t, font=f, fill=col, anchor=anc)

scuro = lambda r: (r.sum(2) < 330)

# ---------------------------------------------------------------- plance
GN = {'boomer': 'Boomer', 'picket': 'Picket', 'patches': 'Patches', 'tantrum': 'Tantrum'}
def blocco(g):
    i = dati.index(f'"{g}": {{"nome"'); return dati[i:dati.index('\n"', i + 20) if '\n"' in dati[i + 20:i + 9000] else i + 9000]
def abil(g): return {int(n): t for n, t in re.findall(r'\n\t(\d+): \["([^"]+)", \["', blocco(g))[:16]}
def riserva(g):
    b = blocco(g); i = b.index('"bp": {'); return {int(n): t for n, t in re.findall(r'(\d): \["([^"]+)"', b[i:b.index('"ab": {')])}
def innate(g):
    b = blocco(g); return re.search(r'"innata": \["([^"]+)"', b)[1], re.search(r'"innata1": \["([^"]+)"', b)[1]
def prof(g):
    b = blocco(g); i = b.index('"prof": {'); return re.findall(r'"([^"]+)": \["', b[i:b.index('"bp": {')])
SX = [488, 609, 728, 851]; SY = [413, 531, 652, 776]
# professioni: x iniziale, centro y, x finale del testo inglese, nome italiano (coordinate su una plancia larga 980)
PROF = {'boomer': [(325, 54, 376, 'Granatiera'), (334, 75, 387, 'Rovistatrice'), (344, 95, 420, 'Artif. di supporto'), (353, 115, 402, 'Occhio di lince')],
 'picket': [(318, 54, 358, 'Capitano'), (328, 75, 354, 'Eroe'), (337, 95, 385, 'Protettore'), (345, 113, 385, 'Guardiano')],
 'patches': [(307, 69, 380, 'Medico da campo'), (317, 88, 361, 'Uomo dei boschi'), (325, 107, 392, 'Misc. di stimolanti')],
 'tantrum': [(327, 62, 363, 'Furioso'), (337, 83, 371, 'Imitatore'), (344, 103, 400, 'Schermagliatore')]}
def giu(g, n):
    if (g, n) in (('boomer', 16), ('tantrum', 12), ('picket', 14)): return 88
    if (g, n) == ('tantrum', 1): return 73
    if g == 'boomer' and n <= 4: return 73
    return (65 if g == 'picket' else 73) if n % 4 == 0 else 58
def plance():
    for g, N in GN.items():
        im = Image.open(f'{SRC}/mat_{N}.jpg').convert('RGB'); k = 1372 / 980; q = k / 1.2
        im = im.resize((1372, round(im.height * 1372 / im.width)), Image.LANCZOS)
        S = lambda *b: [v * k for v in b]; Z = lambda d: int(d * q)
        for x, y, x1, _ in PROF[g]: im = togli(im, S(x - 1, y - 12, x1, y + 14), lambda r: (r.sum(2) < 400) & (r[:, :, 0] < 130), 5)
        for b in [(74, 111, 142, 140), (240, 113, 312, 140), (74, 201, 160, 231), (238, 201, 320, 233)]: im = togli(im, S(*b), lambda r: r.sum(2) < 430)
        im = togli(im, S(78, 284, 330, 324), lambda r: ((r[:, :, 0] - r[:, :, 1]) > 30) & (r.sum(2) < 480), 5)
        im = togli(im, S(342, 294, 404, 318), lambda r: (r.sum(2) < 330) & (r[:, :, 0] < 140), 5)
        im = togli(im, S(455, 278, 905, 299), lambda r: r.sum(2) < 400, 5)
        im = togli(im, S(470, 160, 900, 192), lambda r: r.sum(2) > 330, 5)
        im = togli(im, S(560, 303, 904, 335), lambda r: r.sum(2) > 330, 5)
        for y in SY:
            for x in SX: im = togli(im, S(x - 60, y + 35, min(x + 62, 906), y + giu(g, SY.index(y) * 4 + SX.index(x) + 1)), lambda r: (r.sum(2) < 330) & (r[:, :, 0] < 150), 4, 5)
        # scritte verticali sul bordo
        im = togli(im, S(24, 350, 50, 505), lambda r: r.sum(2) > 330, 5); im = togli(im, S(918, 408, 946, 468), lambda r: r.sum(2) > 330, 5)
        im = togli(im, S(415, 435, 429, 530), lambda r: r.sum(2) < 260, 5); im = togli(im, S(415, 625, 429, 768), lambda r: r.sum(2) < 260, 5)
        D = ImageDraw.Draw(im); P = lambda x, y: (x * k, y * k)
        for x, y, x1, t in PROF[g]: scrivi(D, P(x + 1, y + 1), t, 'boogaloo', Z(20), (424 - x) * k, '#14203a', 'lm')
        for (x, y), t in {(76, 125): 'Salute:', (246, 125): 'Attacco:', (76, 215): 'Destrezza:', (242, 216): 'Difesa:'}.items(): scrivi(D, P(x, y), t, 'electrolize', Z(21), 92 * k, '#1c1410', 'lm')
        i0, i1 = innate(g)
        scrivi(D, P(82, 296), 'Innata: ' + i0, 'electrolize', Z(19), 250 * k, '#8a1a10', 'lm'); scrivi(D, P(82, 315), 'Innata +1: ' + i1, 'electrolize', Z(19), 250 * k, '#8a1a10', 'lm')
        scrivi(D, P(398, 306), 'Distanza' if g == 'boomer' else 'Mischia', 'electrolize', Z(20), 66 * k, '#1c1410', 'rm')
        for j, x in enumerate([492, 580, 668, 758, 850]): scrivi(D, P(x, 288), riserva(g).get(j + 1, '-'), 'electrolize', Z(15), 87 * k, '#101418')
        scrivi(D, P(560, 176), 'Attivi', 'electrolize', Z(21), 90 * k, '#e8eef2'); scrivi(D, P(790, 176), 'Bloccati', 'electrolize', Z(21), 100 * k, '#e8eef2')
        scrivi(D, P(672, 319), 'Piano di riserva', 'electrolize', Z(20), 130 * k, '#e8eef2'); scrivi(D, P(826, 319), '6 Ossa: Innata +1', 'electrolize', Z(17), 140 * k, '#c8d2da')
        for (x, y), t, a in [((37, 428), 'Dadi esauriti', -90), ((931, 438), 'Bottino', 90)]:
            z = Image.new('RGBA', (int(150 * k), int(26 * k))); scrivi(ImageDraw.Draw(z), (z.width / 2, z.height / 2), t, 'electrolize', Z(20), 140 * k, '#cfd4cf'); z = z.rotate(a, expand=True); im.paste(z, (int(x * k - z.width / 2), int(y * k - z.height / 2)), z)
        ab = abil(g)
        for n in range(1, 17):
            x, y = SX[(n - 1) % 4], SY[(n - 1) // 4]; t = ab[n]; f = F('electrolize', Z(16)); par = t.split(' ')
            righe = [t]
            if D.textlength(t, font=f) > 118 * k and len(par) > 1:
                m = min(range(1, len(par)), key=lambda v: abs(len(' '.join(par[:v])) - len(' '.join(par[v:])))); righe = [' '.join(par[:m]), ' '.join(par[m:])]
            for j, r in enumerate(righe): scrivi(D, P(x, y + 43 + j * 15), r, 'electrolize', Z(16), 118 * k, '#15100c')
        im = angoli(im, 40); salva(im, f'mat/{g}.webp', 88)

# ---------------------------------------------------------------- tappeto
def tappeto():
    im = Image.open(f'{SRC}/tappeto.jpg').convert('RGB'); im = im.resize((1600, round(im.height * 1600 / im.width)), Image.LANCZOS); print('tappeto', im.size)
    a = np.array(im).astype(int); w, h = im.size
    x0 = int(w * .80); reg = a[:, x0:]
    n = (reg.sum(2) < 60) ; ys, xs = np.where(n)
    ok = (ys > h * .1) & (ys < h * .9); X0, X1, Y0, Y1 = xs[ok].min() + x0, xs[ok].max() + x0, ys[ok].min(), ys[ok].max(); print('iniziativa', X0, Y0, X1, Y1)
    im = togli(im, (1268, 1262, 1540, 1308), lambda r: r.sum(2) < 260, 7); scrivi(ImageDraw.Draw(im), (1404, 1286), 'INIZIATIVA', 'almendra', 38, 250, '#1a0c06')
    im.save('/tmp/tapp.jpg'); im = angoli(im, 46); salva(im, 'mat/tappeto.webp', 90)

# ---------------------------------------------------------------- chip
CELLE = {'nom': (0, 2), 'drellen': (1, 2), 'mulmesh': (2, 2), 'goblin_king': (3, 2), 'gendricks': (0, 4), 'marrow': (1, 4), 'duster': (2, 4),
 'kobold_tracker': (0, 5), 'kobold_elite': (1, 5), 'kobold_fanatic': (2, 5), 'kobold_greenthumb': (0, 6), 'bone_dragon': (1, 6), 'dragon_elder': (2, 6),
 'dragon_delinquent': (0, 7), 'dragon_hatchling': (1, 7), 'dragon_whelp': (2, 7), 'goblin_sandbagger': (0, 8), 'goblin_alarmist': (1, 8),
 'goblin_bomber': (0, 9), 'goblin_sapper': (1, 9), 'goblin_rioter': (2, 9), 'ferocious_owlbear': (0, 10), 'honor_griffin': (1, 10), 'griffin_howler': (2, 10),
 'owlbear': (0, 11), 'dire_alpha': (1, 11), 'dire_wolf': (2, 11), 'griffin_yearling': (3, 11), 'dire_pup': (4, 11), 'orc_rager': (0, 12), 'orc_warmonger': (1, 12), 'orc_peon': (2, 12), 'orc_scout': (3, 12), 'orc_grunt': (4, 12),
 'troll_sage': (0, 13), 'troll_enforcer': (1, 13), 'troll_brute': (2, 13), 'troll_romper': (3, 13), 'troll_young': (4, 13), 'bog_lurk': (0, 14), 'golden_golem': (1, 14), 'clay_golem': (2, 14), 'bog_frog': (3, 14),
 'bog_pole': (0, 15), 'bog_wyrm': (1, 15), 'stone_golem': (2, 15), 'manticore': (3, 15)}
TONDI = {'boomer': (3, 4), 'boomer1': (4, 4), 'patches': (3, 7), 'patches1': (4, 7), 'picket': (3, 8), 'picket1': (4, 8), 'tantrum': (3, 9), 'tantrum1': (4, 9),
 'nom_r': (0, 1), 'drellen_r': (1, 1), 'mulmesh_r': (2, 1), 'goblin_king_r': (3, 1), 'gendricks_r': (0, 3), 'marrow_r': (1, 3), 'duster_r': (2, 3), 'p1': (4, 2), 'p5': (3, 3), 'p20': (4, 3), 'c1': (0, 0), 'c2': (1, 0), 'c3': (2, 0), 'c4': (3, 0)}
def cella(im, c, r):
    # centri misurati sull'atlante 2931x9999: passo 586 in orizzontale; righe con piccoli scarti
    s = im.width / 557.0
    cy = {0: 55, 1: 167, 2: 279, 3: 390, 4: 501, 5: 612, 6: 725, 7: 836, 8: 947, 9: 1058, 10: 1169, 11: 1281, 12: 1392, 13: 1504, 14: 1615, 15: 1726}[r]
    cx = 55.7 + c * 111.4
    z = im.crop((int((cx - 58) * s), int((cy - 58) * s), int((cx + 58) * s), int((cy + 58) * s)))
    return z
def cerca_cerchio(z, r0=None):
    g = cv2.cvtColor(np.array(z), cv2.COLOR_RGB2GRAY); g = cv2.resize(cv2.GaussianBlur(g, (7, 7), 2), None, fx=.5, fy=.5)
    c = cv2.HoughCircles(g, cv2.HOUGH_GRADIENT, 1.2, 200, param1=90, param2=30, minRadius=int(g.shape[0] * .43), maxRadius=int(g.shape[0] * .495))
    if c is None: return z.width / 2, z.height / 2, z.width * .478
    x, y, r = max(c[0], key=lambda q: q[2] - .8 * (abs(q[0] - g.shape[1] / 2) + abs(q[1] - g.shape[0] / 2))); return x * 2, y * 2, r * 2
def tondo(z, dim=400):
    x, y, r = cerca_cerchio(z); r *= .995
    q = z.crop((int(x - r), int(y - r), int(x + r), int(y + r))).resize((dim, dim), Image.LANCZOS)
    m = Image.new('L', (dim * 2, dim * 2), 0); ImageDraw.Draw(m).ellipse((3, 3, dim * 2 - 4, dim * 2 - 4), fill=255); q = q.convert('RGBA'); q.putalpha(m.resize((dim, dim), Image.LANCZOS)); return q
def nemici():
    import ast
    i = dati.index('const NEMICI := ['); t = dati[i + 16:dati.index('\n]\n', i) + 2]; return ast.literal_eval(t.strip())
def nomi_ab():
    i = dati.index('const ABILITA := {'); return dict(re.findall(r'"(\w+)": \["([^"]+)"', dati[i:dati.index('const EFFETTI')]))
def chip():
    at = Image.open(f'{SRC}/chip_base.jpg').convert('RGB'); osso = Image.open(f'{SRC}/facce/boomer_1_0.png').convert('RGB')
    o = np.array(osso.resize((96, 96))).astype(int); om = (o.sum(2) < 200).astype(np.uint8) * 255
    om[:22, :22] = 0; om = om[12:86, 12:86]; ossa = Image.new('RGBA', (74, 74), (16, 34, 110, 0)); ossa.putalpha(Image.fromarray(om)); ossa = ossa.resize((30, 30), Image.LANCZOS)
    NA = nomi_ab(); fogli = []
    for n in nemici():
        idn, nome, abl = n[0], n[1], n[10]; z = tondo(cella(at, *CELLE[idn]), 480); al = z.getchannel('A'); im = z.convert('RGB')
        foto = idn in ('troll_sage', 'troll_enforcer', 'troll_brute', 'dire_pup', 'orc_rager', 'bog_lurk', 'ferocious_owlbear', 'griffin_howler')
        ti = idn in ('nom', 'drellen', 'mulmesh', 'goblin_king', 'gendricks', 'marrow', 'duster')
        # testo delle abilità
        y0, y1 = (300, 358) if not foto else (292, 350)
        carta = lambda r: (r.sum(2) < 400) | ((r[:, :, 2] - r[:, :, 0]) > 25)
        due = len(abl) >= 3 or any(a[2] > 0 for a in abl)
        im = togli(im, (42 if not foto else 60, y0 - 12, 438 if not foto else 420, 330), carta, 9, 5); im = togli(im, (46 if not foto else 66, 330, 434 if not foto else 414, y1 + 6), carta, 9, 5)
        im = togli(im, (270, y1, 350, y1 + 24), carta, 7, 5); im = togli(im, (150, y1, 212, y1 + 24), carta, 7, 5)
        D = ImageDraw.Draw(im)
        # nome sulla targa
        by = 424 if not foto else 409
        D.rounded_rectangle((150 if not ti else 140, by - 24, 330 if not ti else 340, 474), 6, fill='#1b1613')
        par = nome.replace(', il Capotroll', '').replace(', Signore degli orchi', '').split(' ')
        ng = ' '.join(par)
        if len(ng) > 11 and len(par) > 1:
            m = min(range(1, len(par)), key=lambda q: abs(len(' '.join(par[:q])) - len(' '.join(par[q:]))))
            scrivi(D, (240, by - 9), ' '.join(par[:m]), 'almendra', 24, 172, '#efe6da'); scrivi(D, (240, by + 13), ' '.join(par[m:]), 'almendra', 24, 168, '#efe6da')
        else: scrivi(D, (240, by + 2), ng, 'almendra', 30, 172, '#efe6da')
        voci = [(NA[a[0]].replace('#', str(a[1])), a[2]) for a in abl]
        righe = [voci] if len(voci) < 3 else [voci[:2], voci[2:]]
        def larga(rg, d): return sum(D.textlength(v, font=F('almendra', d)) + 24 * c for v, c in rg) + 22 * (len(rg) - 1)
        for j, rg in enumerate(righe):
            d = 31 if len(voci) == 1 else 27
            while larga(rg, d) > (330 if not foto else 306) - j * 60: d -= 1
            yy = (330 if len(righe) == 1 else 314 + j * 28) - (8 if foto else 0); xx = 240 - larga(rg, d) / 2
            for q, (v, c) in enumerate(rg):
                D.text((xx, yy), v, font=F('almendra', d), fill='#1b1410' if c == 0 else '#10226e', anchor='lm'); xx += D.textlength(v, font=F('almendra', d))
                for _ in range(c): im.paste(ossa, (int(xx) - 2, int(yy) - 13), ossa); xx += 24
                if q < len(rg) - 1: D.ellipse((xx + 8, yy, xx + 14, yy + 6), fill='#1b1410'); xx += 22
        im = im.convert('RGBA'); im.putalpha(al); im = im.resize((384, 384), Image.LANCZOS); salva(im, f'chip/{idn}.webp', 86); fogli.append(im)
    for k, c in TONDI.items(): z = tondo(cella(at, *c), 320); salva(z, f'chip/{k}.webp', 86); fogli.append(z.resize((384, 384)))
    W = 10; S = Image.new('RGB', (W * 300, -(-len(fogli) // W) * 300), '#446')
    for i, f in enumerate(fogli): f = f.resize((300, 300)); S.paste(f, (i % W * 300, i // W * 300), f)
    S.save('/tmp/chip.jpg', quality=88)

# ---------------------------------------------------------------- dadi
def smussa(im, d=112, rag=.17):
    im = im.convert('RGB').resize((d, d), Image.LANCZOS); m = Image.new('L', (d * 4, d * 4), 0); ImageDraw.Draw(m).rounded_rectangle((5, 5, d * 4 - 6, d * 4 - 6), int(d * 4 * rag), fill=255)
    im = im.convert('RGBA'); im.putalpha(m.resize((d, d), Image.LANCZOS)); return im
def dadi():
    for g in GN:
        S = Image.new('RGBA', (6 * 112, 16 * 112))
        for n in range(1, 17):
            for i in range(6):
                f = Image.open(f'{SRC}/facce/{g}_{n}_{i}.png'); f = f.crop((3, 3, 126, 126)); S.paste(smussa(f), (i * 112, (n - 1) * 112))
        salva(S, f'facce/{g}.webp', 90)
    sys.path.insert(0, os.path.dirname(os.path.abspath(SRC))); os.chdir(os.path.dirname(os.path.abspath(SRC))); import inv
    L = json.load(open('dadi.json'))
    def f6(i, c, r, gira=0, cx=(.167, .5, .833), cy=(.5, .833), m=.132):
        im = Image.open(inv.f(L[i][1])).convert('RGB'); w, h = im.size; z = im.crop((int((cx[c] - m) * w), int((cy[r] - m) * h), int((cx[c] + m) * w), int((cy[r] + m) * h))); return z.rotate(gira)
    V = {'att1': f6(0, 0, 0), 'att2': f6(0, 2, 1, 180), 'att0': f6(0, 0, 1), 'dif1': f6(1, 1, 0), 'dif2': f6(1, 2, 1, 180), 'dif0': f6(1, 0, 0),
      'converti': f6(5, 0, 0), 'salva': f6(5, 2, 0), 'rilancia': f6(5, 0, 1),
      'L1': f6(6, 1, 0), 'L3': f6(6, 2, 0), 'L2': f6(7, 0, 0), 'T2': f6(6, 0, 0), 'T1': f6(8, 1, 0), 'T3': f6(8, 2, 0), 'F1': f6(7, 1, 0), 'F3': f6(7, 2, 0), 'F2': f6(8, 0, 0),
      'nom_mangia': f6(30, 0, 0), 'nom_clava': f6(30, 1, 0), 'drellen_ampolla': f6(32, 0, 0), 'drellen_veleno': f6(32, 1, 0), 'duster_mantello': f6(34, 0, 0), 'duster_pugnale': f6(34, 2, 0),
      'goblin_king_corno': f6(54, 0, 0), 'goblin_king_bomba': f6(54, 2, 0), 'gendricks_sfera': f6(55, 0, 0), 'gendricks_mander': f6(55, 2, 0), 'marrow_rabbia': f6(56, 0, 0), 'marrow_cranio': f6(56, 1, 0), 'mulmesh_argento': f6(57, 0, 0), 'mulmesh_ululato': f6(57, 2, 0),
      'e_scherno': f6(23, 0, 0), 'e_disabile': f6(23, 1, 0), 'e_volo': f6(23, 2, 0), 'e_sangue': f6(23, 0, 1), 'e_intoccabile': f6(23, 1, 1), 'e_terrore': f6(23, 2, 1),
      'd1': f6(24, 0, 0), 'v1': f6(24, 1, 0), 'v2': f6(24, 2, 0), 's': f6(24, 0, 1), 'd2': f6(24, 1, 1), 'v3': f6(24, 2, 1, 180)}
    for n in range(1, 7):
        z = Image.new('RGB', (200, 200), '#f0a030'); D = ImageDraw.Draw(z); D.rounded_rectangle((3, 3, 196, 196), 34, outline='#7a4408', width=6); scrivi(D, (100, 104), str(n), 'boogaloo', 150, 150, '#fff6dc', ombra='#7a4408'); V[f'd6{n}'] = z
    for g, c in {'boomer': '#c8a810', 'picket': '#1c48b8', 'patches': '#b81c14', 'tantrum': '#6c7680', 'n': '#28323c'}.items():
        for n in range(1, 8):
            z = Image.new('RGB', (200, 200), c); D = ImageDraw.Draw(z); D.rounded_rectangle((4, 4, 195, 195), 34, outline='#ffffff', width=4); scrivi(D, (100, 104), str(n), 'boogaloo', 150, 150, '#ffffff', ombra='#101010'); V[f'ini_{g}{n}'] = z
    k = list(V); S = Image.new('RGBA', (12 * 112, -(-len(k) // 12) * 112))
    for i, q in enumerate(k): S.paste(smussa(V[q]), (i % 12 * 112, i // 12 * 112))
    os.chdir(R); salva(S, 'facce/comuni.webp', 90); json.dump({q: [i % 12, i // 12] for i, q in enumerate(k)}, open(A + 'facce/comuni.json', 'w')); S.convert('RGB').save('/tmp/comuni.jpg')

# ---------------------------------------------------------------- carte
LO = {0: (.755, 2), 1: (.73, 2), 7: (.75, 2), 8: (.765, 1), 9: (.75, 2), 10: (.645, 2), 11: (.73, 1), 12: (.82, 1), 14: (.785, 1), 15: (.815, 2), 17: (.76, 1.5), 18: (.82, 1), 19: (.725, 2), 20: (.735, 2), 21: (.78, 2), 22: (.64, 2), 23: (.785, 2), 24: (.785, 1), 25: (.665, 1), 26: (.60, 1), 28: (.735, 2), 29: (.715, 2), 30: (.76, 1), 32: (.785, 1), 33: (.825, 1), 35: (.71, 1.5), 36: (.70, 1), 37: (.69, 1), 38: (.775, 2)}
TR = [(.72, 1), (.705, 2), (.705, 1), (.705, 2), (.47, 2), (.735, 1), (.73, 2), (.79, 2), (.67, 2), (.60, 2), (.60, 2), (.76, 2), (.76, 2), (.765, 1), (.68, 2), (.75, 2), (.735, 1), (.68, 2), (.63, 2), (.715, 1)]
def carica(f): return np.array(Image.open(f'{SRC}/{f}.jpg').convert('RGB').resize((750, 1050), Image.LANCZOS))
def fascia(card, base, y0, y1, sf=14):
    """prende base sopra y0 e sotto y1 (frazioni), con sfumatura"""
    y = np.arange(1050)[:, None, None]; m = np.clip((y0 * 1050 - y) / sf + .5, 0, 1) + np.clip((y - y1 * 1050) / sf + .5, 0, 1)
    return (card * (1 - np.clip(m, 0, 1)) + base * np.clip(m, 0, 1)).astype(np.uint8)
def liscia(b, x0, y0, x1, y1, k=61):
    m = np.zeros(b.shape[:2], np.float32); m[y0:y1, x0:x1] = 1; m = cv2.GaussianBlur(m, (31, 31), 0)[:, :, None]
    g = cv2.GaussianBlur(b, (k, k), 0).astype(np.float32); r = np.random.default_rng(3).normal(0, 5, b.shape[:2])[:, :, None]
    return np.clip(b * (1 - m) + (g + r) * m, 0, 255).astype(np.uint8)
def titolo_oro(im, t, y, dim, larg, c0=(255, 214, 90), c1=(190, 50, 20)):
    f = F('almendra', dim); D = ImageDraw.Draw(im)
    while D.textlength(t, font=f) > larg: dim -= 1; f = F('almendra', dim)
    m = Image.new('L', im.size, 0); ImageDraw.Draw(m).text((im.width / 2, y), t, font=f, fill=255, anchor='mm', stroke_width=2)
    D.text((im.width / 2 + 3, y + 5), t, font=f, fill=(20, 8, 4), anchor='mm', stroke_width=6, stroke_fill=(20, 8, 4))
    g = np.zeros((im.height, im.width, 3), np.uint8); k = np.clip((np.arange(im.height) - (y - dim * .45)) / (dim * .9), 0, 1)[:, None]
    g[:] = (np.array(c0) * (1 - k) + np.array(c1) * k)[:, None, :]; im.paste(Image.fromarray(g), (0, 0), m)
def ang(im, r=34):
    m = Image.new('L', im.size, 0); ImageDraw.Draw(m).rounded_rectangle((1, 1, im.width - 2, im.height - 2), r, fill=255); im = im.convert('RGBA'); im.putalpha(m); return im
def carte():
    fogli = []; P = lambda L, q: np.percentile(np.stack(L), q, axis=0).astype(np.uint8)
    L = {i: carica(f'loot_{i:02d}_f') for i in LO}; base = P(list(L.values()), 72)
    for i, (y1, r) in LO.items(): im = ang(Image.fromarray(fascia(L[i], base, .245 if r == 2 else .205 if r == 1.5 else .165, y1))).resize((480, 672), Image.LANCZOS); salva(im, f'carte/bottino_{i:02d}.webp', 82); fogli.append(im)
    T = [carica(f'trove_{i:02d}_r') for i in range(20)]; base = P([t for i, t in enumerate(T)], 72); base = liscia(base, 60, 25, 690, 225)
    for i, (y1, r) in enumerate(TR): im = ang(Image.fromarray(fascia(T[i], base, .232 if r == 2 else .16, y1))).resize((480, 672), Image.LANCZOS); salva(im, f'carte/tesoro_{i:02d}.webp', 82); fogli.append(im)
    base = P([carica(f'trove_{i:02d}_f') for i in range(20)], 80)
    for i in range(20):
        im = Image.fromarray(fascia(carica(f'trove_{i:02d}_f'), base, .0, 2)); a = np.array(im); m = np.zeros(a.shape[:2], np.uint8); r = a[60:306].astype(int); m[60:306] = (((r[:, :, 0] < 165)) | ((r[:, :, 0] > 170) & (r[:, :, 1] > 95) & (r[:, :, 2] < 110) & (r[:, :, 1] > r[:, :, 0] * .5))) * 255; m[:, :80] = 0; m[:, 670:] = 0; m[262:306, :150] = 0; m[262:306, 600:] = 0
        a[40:290] = cv2.GaussianBlur(np.tile(a[300:301].mean(axis=1, keepdims=True), (250, 750, 1)).astype(np.uint8), (5, 5), 0) * 0 + (a[40:290] if False else np.array([214, 62, 24], np.uint8)) if False else a[40:290]
        b = cv2.inpaint(a, cv2.dilate(m, np.ones((9, 9), np.uint8)), 9, cv2.INPAINT_TELEA); b[60:270] = cv2.GaussianBlur(b, (41, 41), 0)[60:270] if False else b[60:270]
        im = Image.fromarray(b); titolo_oro(im, 'TESORO', 165, 118, 560, (255, 230, 120), (200, 60, 10)); im = ang(im).resize((480, 672), Image.LANCZOS); salva(im, f'carte/forziere_{i:02d}.webp', 82); fogli.append(im)
    fr = [carica(f'gen_{i:02d}_f') for i in range(30)]; b = P(fr, 82); b2 = P(fr, 50); b[:170] = b2[:170]; b[930:] = b2[930:]; b[:, :90] = b2[:, :90]; b[:, 660:] = b2[:, 660:]
    a = b.copy(); m = np.zeros(a.shape[:2], np.uint8); m[84:160, 118:640] = 255; a = cv2.inpaint(a, m, 5, cv2.INPAINT_TELEA); a = cv2.inpaint(a, (lambda z: (z.__setitem__((slice(985, 1035), slice(225, 545)), 255), z)[1])(np.zeros(a.shape[:2], np.uint8)), 5, cv2.INPAINT_TELEA)
    im = Image.fromarray(a); titolo_oro(im, 'INCONTRO', 122, 84, 520); im = ang(im); salva(im, 'carte/incontro.webp', 86); fogli.append(im)
    im = Image.fromarray(a); titolo_oro(im, 'TIRANNO', 122, 84, 520, (170, 240, 255), (30, 60, 170)); im = ang(im); salva(im, 'carte/incontro_t.webp', 86)
    b = P([carica(f'gen_{i:02d}_r') for i in range(30)], 80); b = liscia(b, 20, 20, 730, 170, 91); b = liscia(b, 20, 940, 730, 1030, 91); im = ang(Image.fromarray(b)); fogli.append(im)  # la pergamena delle scelte (carte/scelta.webp) viene dal regolamento
    TI = {'nom': 'Nom_2008', 'drellen': 'Drellen_2125', 'duster': 'Duster_2032', 'goblin_king': 'GoblinKing_2117', 'gendricks': 'Gendricks_2123', 'marrow': 'Marrow_2036', 'mulmesh': 'Mulmesh_2039'}
    t = {k: carica(f'tir_{v}_f') for k, v in TI.items()}; base = P(list(t.values()), 70); base = liscia(base, 40, 30, 710, 118)
    for k, y in {'nom': .455, 'drellen': .45, 'duster': .425, 'goblin_king': .415, 'gendricks': .405, 'marrow': .425, 'mulmesh': .42}.items():
        c = fascia(t[k], base, y, 2, 10); c = liscia(c, 545, 974, 742, 1001, 41); im = ang(Image.fromarray(c)); salva(im, f'carte/tiranno_{k}.webp', 84); fogli.append(im)
    W = 13; S = Image.new('RGB', (W * 180, -(-len(fogli) // W) * 252), '#223')
    for i, f in enumerate(fogli): f = f.resize((180, 252)); S.paste(f, (i % W * 180, i // W * 252), f)
    S.save('/tmp/carte.jpg', quality=88)
def icone():
    fogli = []
    def ic(f, cx, cy, r, nome):
        a = np.array(Image.open(f'{SRC}/{f}.jpg').convert('RGB').crop((cx - r, cy - r, cx + r, cy + r))).astype(float)
        lum = a.min(2); al = np.clip((120 - lum) / 70, 0, 1); im = np.dstack([a, al * 255]).astype(np.uint8); im = Image.fromarray(im).resize((96, 96), Image.LANCZOS); salva(im, f'icone/{nome}.webp', 92); fogli.append(im)
    ic('gen_02_r', 71, 980, 42, 'prog'); ic('gen_02_r', 514, 980, 38, 'add'); ic('gen_02_r', 676, 976, 46, 'bottino'); ic('gen_02_r', 697, 60, 40, 'spade'); ic('gen_00_r', 686, 44, 42, 'ragno'); ic('gen_02_r', 613, 92, 36, 'tesoro')
    S = Image.new('RGB', (len(fogli) * 100, 100), '#eed')
    for i, f in enumerate(fogli): S.paste(f, (i * 100, 0), f)
    S.save('/tmp/icone.png')

def niente(): pass   # per gli script delle espansioni, che importano solo le funzioni

for f in (SOLO or ['plance', 'tappeto', 'chip', 'dadi', 'carte', 'icone']): globals()[f]()
