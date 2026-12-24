#!/usr/bin/env python3
"""Grafica dell'espansione Undertow, ricavata dal modulo TTS scomposto. Uso: python3 tools/immagini_u.py <cartella est> [parti]"""
import sys, os
PARTI = sys.argv[2:]; sys.argv = [sys.argv[0], sys.argv[1], 'niente']
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from immagini import *
import immagini as I

def via(im, box, chiaro=False, soglia=30, dil=5, rosso=False):
    """toglie una scritta riconoscendola dal contrasto col fondo vicino, così la trama del tessuto resta"""
    x0, y0, x1, y1 = [int(v) for v in box]; a = np.array(im); reg = a[y0:y1, x0:x1].copy()
    g = reg.astype(int).sum(2) / 3; fondo = np.median(g); d = (g - fondo) if chiaro else (fondo - g)
    m = d > soglia
    if not chiaro: m &= g < 95
    if rosso: m = ((reg[:, :, 0].astype(int) - reg[:, :, 1]) > 26) & (g < 125)
    m = cv2.dilate(m.astype(np.uint8) * 255, np.ones((dil, dil), np.uint8)); f = cv2.inpaint(reg, m, 4, cv2.INPAINT_TELEA)
    r = np.random.default_rng(5).normal(0, 9, g.shape); r = cv2.GaussianBlur(r, (3, 3), 0) * 1.6
    f = np.where(m[:, :, None] > 0, np.clip(f + r[:, :, None], 0, 255), reg).astype(np.uint8); a[y0:y1, x0:x1] = f; return Image.fromarray(a)

def verticale(im, k, x, y, t, a, dim, col='#cfd4cf'):
    z = Image.new('RGBA', (int(150 * k), int(26 * k))); scrivi(ImageDraw.Draw(z), (z.width / 2, z.height / 2), t, 'electrolize', dim, 140 * k, col)
    z = z.rotate(a, expand=True); im.paste(z, (int(x * k - z.width / 2), int(y * k - z.height / 2)), z)

# professioni: x del testo, centro y, x finale
PR = {'stanza': [(317, 60, 377, 'Cantastorie'), (326, 79, 400, 'Urlatrice'), (336, 99, 420, 'Musicoterapeuta'), (345, 118, 402, 'Metallara')],
      'dusterg': [(315, 54, 362, 'Assassina'), (324, 75, 381, 'Sopravvissuta'), (333, 94, 388, 'Inventrice'), (343, 114, 398, 'Sorella dei lupi')]}
def plance_u():
    for g in ['stanza', 'dusterg']:
        st = g == 'stanza'
        im = Image.open(f'{SRC}/plancia_{g}.jpg').convert('RGB'); k = 1372 / 980; q = k / 1.2
        im = im.resize((1372, round(im.height * 1372 / im.width)), Image.LANCZOS)
        S = lambda *b: [v * k for v in b]; Z = lambda d: int(d * q); P = lambda x, y: (x * k, y * k)
        for x, y, x1, _ in PR[g]: im = togli(im, S(x - 2, y - 11, x1 + 3, y + 11), lambda r: (r.sum(2) < 400) & (r[:, :, 0] < 130), 5)
        dy = 0 if st else -2
        for b in [(78, 114, 142, 134), (244, 116, 306, 140), (74, 204, 158, 228), (240, 206, 316, 230)]: im = togli(im, S(b[0], b[1] + dy, b[2], b[3] + dy), lambda r: r.sum(2) < 430)
        rosso = lambda r: ((r[:, :, 0] - r[:, :, 1]) > 26) & ((r[:, :, 0] - r[:, :, 2]) > 20) & (r.sum(2) < 400)
        if st: im = via(im, S(78, 288, 218, 307), rosso=True, dil=7); im = via(im, S(78, 304, 252, 323), rosso=True, dil=7)
        else: im = togli(im, S(78, 285, 274, 324), rosso, 5)
        im = togli(im, S(344, 294, 398, 320) if st else S(304, 290, 420, 316), lambda r: (r.sum(2) < 330) & (r[:, :, 0] < 140), 5)
        im = togli(im, S(604, 168, 684, 188) if st else S(574, 165, 654, 186), lambda r: r.sum(2) > 330, 5)
        im = togli(im, S(851, 166, 904, 187) if st else S(804, 165, 880, 186), lambda r: r.sum(2) > 330, 5)
        im = togli(im, S(628, 309, 730, 331), lambda r: r.sum(2) > 330, 5); im = via(im, S(756, 308, 880, 332), True, 14, 7) if st else togli(im, S(756, 308, 880, 332), lambda r: r.sum(2) > 280, 5)
        im = via(im, S(455, 281, 905, 299), soglia=40)
        for y in SY:
            for x in SX:
                n = SY.index(y) * 4 + SX.index(x) + 1; giu = 73 if n in ((6, 12, 16) if st else (4, 8, 13)) else 70 if n in ((1, 2, 3, 4, 5, 7, 8, 9, 10, 11) if st else (6, 9, 12)) else 56
                im = via(im, S(x - 56 if st or n not in (1, 13) else 436 if n == 1 else 452, y + 33, min(x + 62, 906), y + giu), soglia=38)
        im = via(im, S(28, 354, 47, 498 if st else 474), True, 25); im = via(im, S(919, 416, 938, 462), True, 25)
        im = via(im, S(414, 430, 429, 532), soglia=30); im = via(im, S(414, 628, 429, 768 if st else 706), soglia=30)
        D = ImageDraw.Draw(im)
        for x, y, x1, t in PR[g]: scrivi(D, P(x + 1, y + 1), t, 'boogaloo', Z(20), (424 - x) * k, '#14203a', 'lm')
        for (x, y), t in {(82, 125): 'Salute:', (250, 128): 'Attacco:', (80, 216): 'Destrezza:', (244, 218): 'Difesa:'}.items(): scrivi(D, P(x, y + dy), t, 'electrolize', Z(21), 80 * k, '#1c1410', 'lm')
        i0, i1 = innate(g)
        scrivi(D, P(82, 297), 'Innata: ' + i0, 'electrolize', Z(18), (150 if st else 215) * k, '#8a1a10', 'lm'); scrivi(D, P(82, 314), '+1: ' + i1 if st else 'Innata +1: ' + i1, 'electrolize', Z(18), (172 if st else 215) * k, '#8a1a10', 'lm')
        scrivi(D, P(398 if st else 416, 306 if st else 303), 'Mischia' if st else 'Mischia o distanza', 'electrolize', Z(19), 116 * k, '#1c1410', 'rm')
        for j, x in enumerate([492, 580, 668, 758, 850]): scrivi(D, P(x, 290), riserva(g).get(j + 1, '-').replace(' del branco', ' di branco'), 'electrolize', Z(14), 84 * k, '#101418')
        xa, xl = (642, 878) if st else (612, 840)
        scrivi(D, P(xa, 178 if st else 176), 'Attivi', 'electrolize', Z(20), 76 * k, '#e8eef2'); scrivi(D, P(xl, 177 if st else 176), 'Bloccati', 'electrolize', Z(20), 54 * k if st else 80 * k, '#e8eef2')
        scrivi(D, P(678, 320), 'Piano di riserva', 'electrolize', Z(20), 102 * k, '#e8eef2'); scrivi(D, P(820, 320), '6 Ossa: Innata +1', 'electrolize', Z(16), 130 * k, '#c8d2da')
        verticale(im, k, 37, 428 if st else 405, 'Dadi esauriti' if st else 'Esauriti', -90, Z(20)); verticale(im, k, 929, 438, 'Bottino', 90, Z(20))
        ab = abil(g)
        for n in range(1, 17):
            x, y = SX[(n - 1) % 4], SY[(n - 1) // 4]; t = ab[n]; f = F('electrolize', Z(16)); par = t.split(' '); righe = [t]
            if D.textlength(t, font=f) > 116 * k and len(par) > 1:
                m = min(range(1, len(par)), key=lambda v: abs(len(' '.join(par[:v])) - len(' '.join(par[v:])))); righe = [' '.join(par[:m]), ' '.join(par[m:])]
            for j, r in enumerate(righe): scrivi(D, P(x, y + 42 + j * 15), r, 'electrolize', Z(16), 116 * k, '#15100c')
        im = angoli(im, 66); salva(im, f'mat/{g}.webp', 88); im.convert('RGB').save(f'/tmp/p_{g}.jpg')

def tappeti_u():
    for f, n in [('tapp_terra', 'terra'), ('tapp_zattera', 'acqua')]:
        im = Image.open(f'{SRC}/{f}.jpg').convert('RGB'); s = im.width / 900
        im = im.crop((int(1 * s), int(401 * s), int(439 * s), int(899 * s))).rotate(-90, expand=True)
        im = im.resize((1700, round(im.height * 1700 / im.width)), Image.LANCZOS); k = 1700 / 498
        x0, y0, x1, y1 = [int(v * k) for v in (209, 63, 301, 82)]
        im = togli(im, (x0 + 12, y0 + 12, x1 - 12, y1 - 10), lambda r: r.sum(2) < 250, 7)
        scrivi(ImageDraw.Draw(im), ((x0 + x1) / 2, (y0 + y1) / 2 + 2), 'INIZIATIVA', 'almendra', 40, x1 - x0 - 40, '#1a0c06')
        im = angoli(im, 60); salva(im, f'mat/tappeto_{n}.webp', 88); print(n, im.size); im.convert('RGB').save(f'/tmp/t_{n}.jpg')

ALTI = ['chimp_halfwit', 'goblin_devastator', 'goblin_broadcaster', 'chimp_sentinel', 'goblin_qguard', 'abrogator', 'mechorilla', 'kobold_ironclad', 'mech_swarm', 'mech_darter', 'abom_prototype', 'spiderbot', 'mech_hound', 'tent6', 'tent7', 'tent8', 'tent4', 'goblin_queen', 'volkesh', 'kollossum', 'abominio', 'guru_gwins', 'guru_toblin', 'dragon_juvenile', 'chimp_acrobat', 'kobold_tenderfoot', 'ape_impostor', 'nobulous', 'primate_trapsmith', 'goblin_artificer', 'dragon_breecher']
CU = {'mech_swarm': (2, 3), 'mech_darter': (0, 4), 'abom_prototype': (1, 4), 'spiderbot': (2, 4), 'mech_hound': (3, 4), 'krelln_largemouth': (4, 4),
 'chimp_acrobat': (0, 5), 'krelln_skittish': (1, 5), 'krelln_waterwraith': (2, 5), 'krelln_lurer': (3, 5), 'krelln_undertoad': (4, 5),
 'minikin_monkey': (0, 6), 'timid_geophage': (1, 6), 'chimp_halfwit': (2, 6), 'goblin_devastator': (3, 6), 'goblin_broadcaster': (4, 6),
 'goblin_dabbler': (0, 7), 'goblin_mutant': (1, 7), 'plated_kobold': (2, 7), 'dragon_bitty': (3, 7), 'kobold_tenderfoot': (4, 7),
 'kobold_collector': (0, 8), 'primate_trapsmith': (1, 8), 'ape_impostor': (2, 8), 'chimp_sentinel': (3, 8), 'goblin_qguard': (4, 8),
 'goblin_artificer': (0, 9), 'goblin_demolitionist': (1, 9), 'dragon_grounder': (2, 9), 'dragon_breecher': (3, 9), 'dragon_juvenile': (4, 9),
 'guru_toblin': (0, 10), 'abrogator': (1, 10), 'mechorilla': (2, 10), 'furious_gorilla': (3, 10), 'kobold_ironclad': (4, 10),
 'barnacle': (4, 12), 'tent1': (0, 13), 'tent2': (1, 13), 'tent3': (2, 13), 'tent4': (3, 13), 'tent5': (4, 13), 'tent6': (0, 14), 'tent7': (1, 14), 'tent8': (2, 14),
 'abominio': (4, 15), 'kollossum': (0, 16), 'volkesh': (1, 16), 'goblin_queen': (2, 16), 'nobulous': (3, 16)}
TU = {'nightshade_r': (0, 0), 'nightshade': (0, 1), 'dusterg': (1, 0), 'stanza': (2, 0), 'dusterg1': (1, 1), 'stanza1': (2, 1), 'relitto1': (3, 0), 'relitto2': (3, 1), 'relitto3': (2, 2), 'relitto4': (3, 2),
 'roccia1': (0, 2), 'roccia2': (1, 2), 'roccia3': (0, 3), 'roccia4': (1, 3), 'pm3': (4, 0), 'pk3': (4, 1), 'barnacle_r': (3, 12), 'kollossum_r': (3, 14), 'volkesh_r': (0, 15), 'goblin_queen_r': (1, 15), 'nobulous_r': (2, 15), 'abominio_r': (3, 15)}
def cella_u(im, c, r):
    s = im.width / 1172; cx, cy = 117.2 + c * 234.4, 117.5 + r * 234.7
    return im.crop([int(v * s) for v in (cx - 121, cy - 121, cx + 121, cy + 121)])
def cerchio(z, dim):
    """il gettone e' il disco chiaro su fondo nero: centro e raggio dai bordi"""
    a = np.array(z).astype(int).sum(2); h, w = a.shape; m = (a > 95).astype(np.uint8); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    m[:int(h * .02)] = 0; x, y, r = cerca_cerchio(z)
    if abs(x - w / 2) > w * .05 or abs(y - h / 2) > h * .05 or not .44 * w < r < .5 * w: x, y, r = w / 2, h / 2, w * .478
    r *= .985; q = z.crop((int(x - r), int(y - r), int(x + r), int(y + r))).resize((dim, dim), Image.LANCZOS)
    k = Image.new('L', (dim * 2, dim * 2), 0); ImageDraw.Draw(k).ellipse((3, 3, dim * 2 - 4, dim * 2 - 4), fill=255); q = q.convert('RGBA'); q.putalpha(k.resize((dim, dim), Image.LANCZOS)); return q
def chip_u():
    at = Image.open(f'{SRC}/chip_und.jpg').convert('RGB'); osso = Image.open(f'{SRC}/facce/boomer_1_0.png').convert('RGB')
    o = np.array(osso.resize((96, 96))).astype(int); om = (o.sum(2) < 200).astype(np.uint8) * 255
    om[:22, :22] = 0; om = om[12:86, 12:86]; ossa = Image.new('RGBA', (74, 74), (30, 40, 140, 0)); ossa.putalpha(Image.fromarray(om)); ossa = ossa.resize((28, 28), Image.LANCZOS)
    NA = nomi_ab(); fogli = []
    for n in nemici():
        idn, nome, abl = n[0], n[1], n[10]
        if idn != 'guru_gwins' and idn not in CU: continue
        if idn == 'guru_gwins':
            z = Image.open(f'{SRC}/gwins.png').convert('RGB'); z = z.crop((17, 17, z.width - 17, z.height - 17)).resize((480, 480), Image.LANCZOS)
            f = z.filter(ImageFilter.GaussianBlur(2.6)); mm = Image.new('L', (480, 480), 0); ImageDraw.Draw(mm).ellipse((130, 60, 350, 285), fill=255); z.paste(f, (0, 0), mm.filter(ImageFilter.GaussianBlur(9)))
            kk = Image.new('L', (960, 960), 0); ImageDraw.Draw(kk).ellipse((3, 3, 956, 956), fill=255); z = z.convert('RGBA'); z.putalpha(kk.resize((480, 480), Image.LANCZOS))
        else: z = cerchio(cella_u(at, *CU[idn]), 480)
        al = z.getchannel('A'); im = z.convert('RGB'); ti = n[2] == 0; ten = idn.startswith('tent')
        a = np.array(im); x0, x1 = (72, 410); y1 = 364
        y0 = 268 if idn in ALTI else 283
        if idn in ('chimp_sentinel', 'goblin_qguard', 'dragon_juvenile', 'tent7', 'tent8', 'guru_toblin', 'mechorilla', 'kollossum', 'guru_gwins', 'abrogator'): x0, x1 = 58, 420
        reg = a[y0:y1, x0:x1].copy(); g = reg.astype(int).sum(2) / 3
        fondo = cv2.GaussianBlur(cv2.dilate(g.astype(np.float32), np.ones((25, 25))), (31, 31), 0); m = ((fondo - g > 48) | ((reg[:, :, 2].astype(int) - reg[:, :, 0]) > 30))
        if ten and not abl: m[:] = False
        if ten and abl: # i tentacoli 3, 4 e 5 entrano nella zona del testo
            yy, xx = np.mgrid[y0:y1, x0:x1]; lim = {'tent4': (72, 268), 'tent3': (150, 398)}.get(idn, (84, 398)); m &= (xx > lim[0]) & (xx < lim[1]) & (yy > (300 if idn in ('tent3', 'tent5') else 268))
        m = cv2.dilate(m.astype(np.uint8) * 255, np.ones((7, 7), np.uint8)); f = cv2.inpaint(reg, m, 6, cv2.INPAINT_TELEA)
        rn = cv2.GaussianBlur(np.random.default_rng(4).normal(0, 9, g.shape), (3, 3), 0) * 1.3
        a[y0:y1, x0:x1] = np.where(m[:, :, None] > 0, np.clip(f + rn[:, :, None], 0, 255), reg).astype(np.uint8); im = Image.fromarray(a)
        D = ImageDraw.Draw(im); by = 402
        D.polygon([(156, by - 21), (324, by - 21), (324, 436), (296, 460), (184, 460), (156, 436)], fill='#1a1714')
        par = nome.split(' '); ng = nome
        if len(ng) > 11 and len(par) > 1:
            q = min(range(1, len(par)), key=lambda q: abs(len(' '.join(par[:q])) - len(' '.join(par[q:]))))
            scrivi(D, (240, by - 6), ' '.join(par[:q]), 'almendra', 24, 164, '#efe6da'); scrivi(D, (240, by + 17), ' '.join(par[q:]), 'almendra', 24, 158, '#efe6da')
        else: scrivi(D, (240, by + 5), ng, 'almendra', 29, 164, '#efe6da')
        voci = [(NA[v[0]].replace('#', str(v[1])), v[2]) for v in abl]
        if voci:
            righe = [voci] if len(voci) < 3 else [voci[:2], voci[2:]]
            larga = lambda rg, d: sum(D.textlength(v, font=F('almendra', d)) + 24 * c for v, c in rg) + 22 * (len(rg) - 1)
            cx = {'tent4': 178}.get(idn, 240)
            if len(voci) == 2 and larga(voci, 28) > 272: righe = [voci[:1], voci[1:]]
            for j, rg in enumerate(righe):
                d = 32 if len(voci) == 1 else 30
                while larga(rg, d) > (300 if cx == 240 else 150) - j * 20: d -= 1
                yy = 314 if len(righe) == 1 else 299 + j * 30; xx = cx - larga(rg, d) / 2
                for q, (v, c) in enumerate(rg):
                    D.text((xx, yy), v, font=F('almendra', d), fill='#17130f' if c == 0 else '#1d2894', anchor='lm'); xx += D.textlength(v, font=F('almendra', d))
                    for _ in range(c): im.paste(ossa, (int(xx) - 1, int(yy) - 13), ossa); xx += 24
                    if q < len(rg) - 1: D.ellipse((xx + 8, yy, xx + 14, yy + 6), fill='#17130f'); xx += 22
        im = im.convert('RGBA'); im.putalpha(al); im = im.resize((384, 384), Image.LANCZOS); salva(im, f'chip/{idn}.webp', 86); fogli.append(im)
    for k, c in TU.items(): z = cerchio(cella_u(at, *c), 384 if k.endswith('_r') or k.startswith('n') else 320); salva(z, f'chip/{k}.webp', 86); fogli.append(z.resize((384, 384)))
    W = 9; S = Image.new('RGB', (W * 220, -(-len(fogli) // W) * 220), '#446')
    for i, f in enumerate(fogli): f = f.resize((220, 220)); S.paste(f, (i % W * 220, i // W * 220), f)
    S.save('/tmp/chipu.jpg', quality=88); print(S.size, len(fogli))

RIGHE = {'stanza': ([123, 230, 336, 442, 549, 655], {1: 41, 8: 138, 11: 235, 2: 1066, 5: 1160, 6: 1256, 7: 1352, 10: 1447, 3: 1608, 4: 1703, 9: 1798, 13: 1963, 14: 2057, 15: 2153, 12: 2312, 16: 2406}, {1: 0, 8: -5, 11: -5, 2: -9, 5: -5, 6: -5, 7: -5, 10: -5, 3: -5, 4: -5, 9: -5, 13: -12, 14: -12, 15: -12, 12: -12, 16: -12}),
 'dusterg': ([30, 137, 243, 349, 455, 562], {1: 52, 6: 162, 7: 273, 2: 450, 3: 561, 5: 738, 9: 849, 10: 959, 11: 1075, 13: 1252, 14: 1381, 15: 1500, 12: 1609, 16: 1789, 4: 1968, 8: 2078}, {12: -3})}
def dadi_u():
    for g, (xs, ys, dx) in RIGHE.items():
        N = {'stanza': 'Stanza', 'dusterg': 'Duster'}[g]; a = Image.open(f'{SRC}/rif_{N}_URL.jpg').convert('RGB'); k = a.width / 1500; a = a.crop((int(980 * k), int(230 * k), int(1420 * k), int(1640 * k))); q = a.width / 804
        gr = np.array(a.convert('L')).astype(float); S = Image.new('RGBA', (6 * 112, 16 * 112))
        for n, y in ys.items():
            for i, x in enumerate(xs):
                l = 84 * q; bx, by = (x + dx.get(n, 0)) * q, y * q; best = None
                for oy in range(-12, 13, 1):
                    for ox in range(-12, 13, 1):
                        X, Y, L = int(bx + ox), int(by + oy), int(l); c = gr[Y + 45:Y + L - 45, X].mean() + gr[Y + 45:Y + L - 45, X + L - 1].mean() + gr[Y + L - 1, X + 30:X + L - 30].mean() + gr[Y, X + 60:X + L - 50].mean()
                        if n == 13 and g == 'dusterg': c = abs(ox) + abs(oy)
                        if best is None or c < best[0]: best = (c, X, Y, L)
                _, X, Y, L = best; f = a.crop((X + 3, Y + 3, X + L - 3, Y + L - 3))
                if g == 'stanza' and n == 16 and i >= 4:   # la faccia finisce sotto un foglio: il fondo arriva dal dado accanto
                    pass
                S.paste(smussa(f), (i * 112, (n - 1) * 112))
        salva(S, f'facce/{g}.webp', 90); z = Image.new('RGB', S.size, '#335'); z.paste(S, (0, 0), S); z.save(f'/tmp/f_{g}.jpg')
    V = {}
    def t6(f, c, r, gira=0):
        im = Image.open(f'{SRC}/dado_{f}.png').convert('RGB'); s = im.width / 600; x, y = 26 + 200 * c, 226 + 200 * r; return im.crop([int(v * s) for v in (x, y, x + 148, y + 148)]).rotate(gira)
    for f, t, l in [('Barnacle_2', 'barnacle', [('ritira', 0, 0), ('avvolgi', 1, 0)]), ('Goblin_3', 'goblin_queen', [('adunata', 0, 0), ('bomba2', 1, 0), ('bomba4', 2, 0), ('bomba6', 2, 1, 180)]),
      ('Volkesh_4', 'volkesh', [('scaglie', 0, 0), ('anello', 1, 0), ('incendia', 2, 1)]), ('Kollossum_5', 'kollossum', [('sinapsi', 0, 0), ('sfida', 1, 0)]),
      ('Nobulous_6', 'abominio', [('overclock', 0, 0), ('codice', 1, 0), ('chiave', 2, 0)]), ('Nobulous_7', 'nobulous', [('riavvia', 0, 0), ('infarto', 1, 0), ('esplode', 2, 0)])]:
        for z in l: V[f'{t}_{z[0]}'] = t6(f, *z[1:])
    V['goblin_queen_bomba'] = V['goblin_queen_bomba4']
    os.chdir(os.path.dirname(os.path.abspath(SRC))); sys.path.insert(0, os.getcwd()); import inv
    lb = Image.open(inv.f(json.load(open('dadi.json'))[2][1])).convert('RGB'); s = lb.width / 700; os.chdir(R)
    for n, (c, r, g) in {'bott1': (0, 0, 0), 'bott2': (1, 1, 0), 'bott3': (0, 1, 180), 'bott4': (1, 0, 0), 'bott5': (2, 0, 0), 'bott6': (2, 1, 0)}.items():
        x, y = 117 + 233.3 * c, 350 + 233.3 * r; V[n] = lb.crop([int(v * s) for v in (x - 96, y - 96, x + 96, y + 96)]).rotate(g)
    for g, c in {'stanza': '#1f8f82', 'dusterg': '#c2185b'}.items():
        for n in range(1, 8):
            z = Image.new('RGB', (200, 200), c); D = ImageDraw.Draw(z); D.rounded_rectangle((4, 4, 195, 195), 34, outline='#ffffff', width=4); scrivi(D, (100, 104), str(n), 'boogaloo', 150, 150, '#ffffff', ombra='#101010'); V[f'ini_{g}{n}'] = z
    k = list(V); S = Image.new('RGBA', (12 * 112, -(-len(k) // 12) * 112))
    for i, q in enumerate(k): S.paste(smussa(V[q]), (i % 12 * 112, i // 12 * 112))
    salva(S, 'facce/comuni_u.webp', 90); json.dump({q: [i % 12, i // 12] for i, q in enumerate(k)}, open(A + 'facce/comuni_u.json', 'w')); z = Image.new('RGB', S.size, '#335'); z.paste(S, (0, 0), S); z.save('/tmp/comuni_u.jpg')

LU = {0: (2, .682), 1: (2, .73), 2: (1, .755), 3: (1, .65), 4: None, 5: (1, .77), 6: (2, .72), 7: (2, .72), 8: (2, .72), 9: (1.4, .61), 10: (1.9, .535), 11: (2, .652), 12: (1, .77), 13: (2, .595), 14: (2, .69), 15: (2, .745), 16: (2, .77), 17: (2, .725), 18: (1.7, .558), 19: (2, .66), 20: (2, .632), 21: (2, .775),
 22: (2, .73), 23: (1, .75), 24: (1, .74), 25: None, 26: (2, .81), 27: None, 28: (2, .56), 29: None, 30: (1, .70), 31: (2, .74), 32: (2, .72)}
ART = {4: (.47, .262, .99, .60), 25: (.44, .15, .97, .775), 27: (.50, .255, .99, .775), 29: (.475, .262, .99, .565), 'squid': (.45, .235, .99, .705)}   # disegni con il testo accanto
LT = [(1, .575), (1, .685), (1, .60), (2, .66), (1.3, .60), (1.6, .645), (1, .68), None, (1, .69), (1, .65), (1, .69), (1, .585)]
def carica_u(n, lato):
    import glob
    f = glob.glob(f'{SRC}/u2/{n}_*_{lato}.png')[0]; return np.array(Image.open(f).convert('RGB').resize((750, 1050), Image.LANCZOS))
def a_parte(card, base, box):
    """riporta sul fondo pulito solo il disegno, spostandolo al centro"""
    x0, y0, x1, y1 = int(box[0] * 750), int(box[1] * 1050), int(box[2] * 750), int(box[3] * 1050); w, h = x1 - x0, y1 - y0
    X = (750 - w) // 2; Y = int(.45 * 1050 - h / 2); q = np.clip(card[y0:y1, x0:x1].astype(float) / np.maximum(12, base[y0:y1, x0:x1].astype(float)), 0, 1.12)
    m = np.zeros((h, w), np.float32); m[16:h - 16, 16:w - 16] = 1; m = cv2.GaussianBlur(m, (25, 25), 0)[:, :, None]; b = base.astype(float).copy(); b[Y:Y + h, X:X + w] *= (1 - m) + q * m; return np.clip(b, 0, 255).astype(np.uint8)
def carte_u():
    fogli = []; P = lambda L, q: np.percentile(np.stack(L), q, axis=0).astype(np.uint8); alto = {1: .172, 1.3: .185, 1.4: .20, 1.6: .215, 1.7: .225, 1.9: .262, 2: .258}
    L = {i: carica_u(f'Undertow_loot_{i:02d}', 'a') for i in LU}; base = P(list(L.values()), 74); base = liscia(base, 70, 60, 690, 262); base = liscia(base, 45, 640, 705, 1005, 41)
    for i, v in LU.items():
        c = a_parte(L[i], base, ART[i]) if v is None else fascia(L[i], base, alto[v[0]], v[1], 34)
        im = ang(Image.fromarray(c)).resize((480, 672), Image.LANCZOS); salva(im, f'carte/bottino_{100 + i}.webp', 82); fogli.append(im)
    T = [carica_u(f'Undertow_loot_{33 + i}', 'b') for i in range(12)]; base = P(T, 80); base = liscia(base, 60, 25, 690, 225); base = liscia(base, 45, 600, 705, 1005, 41)
    for i, v in enumerate(LT):
        c = a_parte(T[i], base, ART['squid']) if v is None else fascia(T[i], base, alto[v[0]], v[1], 34)
        im = ang(Image.fromarray(c)).resize((480, 672), Image.LANCZOS); salva(im, f'carte/tesoro_{20 + i:02d}.webp', 82); fogli.append(im)
    for i in range(12):
        a = carica_u(f'Undertow_loot_{33 + i}', 'a'); m = np.zeros(a.shape[:2], np.uint8); fine = 300 if i not in (4, 6) else 290; r = a[60:fine].astype(int)
        m[60:fine] = ((r[:, :, 0] < 165) | ((r[:, :, 0] > 170) & (r[:, :, 1] > 95) & (r[:, :, 2] < 110) & (r[:, :, 1] > r[:, :, 0] * .5))) * 255; m[:, :80] = 0; m[:, 670:] = 0; m[262:306, :150] = 0; m[262:306, 600:] = 0
        b = cv2.inpaint(a, cv2.dilate(m, np.ones((9, 9), np.uint8)), 9, cv2.INPAINT_TELEA); im = Image.fromarray(b); titolo_oro(im, 'TESORO', 165, 118, 560, (255, 230, 120), (200, 60, 10))
        im = ang(im).resize((480, 672), Image.LANCZOS); salva(im, f'carte/forziere_{20 + i:02d}.webp', 82); fogli.append(im)
    TI = {'nom': 'Nom_2008', 'drellen': 'Drellen_2125', 'duster': 'Duster_2032', 'goblin_king': 'GoblinKing_2117', 'gendricks': 'Gendricks_2123', 'marrow': 'Marrow_2036', 'mulmesh': 'Mulmesh_2039'}
    N = {'barnacle': ('Barnacle_tray_02', [(0, 0, 240, 126), (124, 126, 195, 137)]), 'goblin_queen': ('Goblin_Queen_tray_11', [(0, 0, 240, 130), (0, 126, 195, 157), (124, 157, 195, 169)]),
      'volkesh': ('Volkesh_tray_02', [(0, 0, 240, 130), (0, 126, 195, 133), (92, 133, 150, 157), (150, 133, 199, 218), (124, 208, 212, 226), (111, 226, 212, 257)]), 'kollossum': ('Kollossum_tray_03', [(0, 0, 240, 130), (0, 126, 195, 167), (128, 167, 194, 190), (152, 190, 194, 213)]),
      'nobulous': ('Nobulous_tray_07', [(0, 0, 240, 130), (0, 126, 195, 169), (128, 169, 199, 190), (121, 184, 199, 236)])}
    t = {k: carica(f'tir_{v}_f') for k, v in TI.items()}; tu = {k: carica_u(v[0], 'a') for k, v in N.items()}; base = P(list(t.values()) + list(tu.values()), 74); base = liscia(base, 40, 30, 710, 118); base = liscia(base, 130, 120, 610, 420, 41)
    chiaro = P(list(t.values()) + list(tu.values()), 96); chiaro = cv2.GaussianBlur(chiaro, (45, 45), 0); mm = np.zeros((1050, 750), np.float32); mm[395:830, 150:606] = 1; mm = cv2.GaussianBlur(mm, (41, 41), 0)[:, :, None]
    gr = np.random.default_rng(8).normal(0, 4, (1050, 750, 1)); base = np.clip(base * (1 - mm) + (chiaro + gr) * mm, 0, 255).astype(np.uint8)
    for k, (_, rr) in N.items():
        m = np.zeros((1050, 750), np.float32)
        for x0, y0, x1, y1 in rr: m[int(y0 * 3.125):int(y1 * 3.125), int(x0 * 3.125):int(x1 * 3.125)] = 1
        bad = tu[k].copy(); m = cv2.GaussianBlur(m, (13, 13), 0)[:, :, None]; c = (bad * (1 - m) + base * m).astype(np.uint8); c = liscia(c, 508, 958, 742, 1000, 41)
        im = ang(Image.fromarray(c)); salva(im, f'carte/tiranno_{k}.webp', 84); fogli.append(im)
    W = 13; S = Image.new('RGB', (W * 150, -(-len(fogli) // W) * 210), '#223')
    for i, f in enumerate(fogli): f = f.resize((150, 210)); S.paste(f, (i % W * 150, i // W * 210), f)
    S.save('/tmp/carteu.jpg', quality=90)

if __name__ == '__main__':
    for f in (PARTI or ['plance_u', 'tappeti_u', 'chip_u', 'dadi_u', 'carte_u']): globals()[f]()
