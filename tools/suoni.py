#!/usr/bin/env python3
"""Crea i suoni del gioco (sintesi, nessun campione esterno). Uso: python3 tools/suoni.py"""
import numpy as np, wave, os
R = 22050; A = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'suoni') + '/'
rng = np.random.default_rng(5)
def salva(n, x):
    x = x / max(1e-6, abs(x).max()) * .8; w = wave.open(A + n + '.wav', 'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype(np.int16).tobytes()); w.close()
T = lambda s: np.arange(int(R * s)) / R
def tac(f, d, k=60, rum=.5): t = T(d); return (np.sin(2 * np.pi * f * t) + .5 * np.sin(2 * np.pi * f * 2.7 * t) + rum * rng.normal(size=t.size)) * np.exp(-t * k)
def metti(x, y, s): i = int(s * R); n = min(len(y), len(x) - i); x[i:i + n] += y[:n]
x = np.zeros(int(.75 * R)); p = 0.02
for i in range(13): metti(x, tac(rng.uniform(700, 1500), .06, 90) * rng.uniform(.4, 1) * (1 - i / 18), p); p += rng.uniform(.025, .075)
salva('dadi', x)
salva('clic', tac(900, .05, 120, .3)); salva('chip', tac(1900, .1, 55, .2) + tac(2600, .1, 70, .1))
t = T(.3); salva('colpo', np.sin(2 * np.pi * (150 * np.exp(-t * 9) + 50) * t) * np.exp(-t * 14) + .7 * rng.normal(size=t.size) * np.exp(-t * 35))
t = T(.3); salva('parata', sum(np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, d in [(1240, 12), (2110, 16), (3370, 22)]))
t = T(.55); salva('cura', sum(np.sin(2 * np.pi * f * np.maximum(0, t - s)) * np.exp(-np.maximum(0, t - s) * 9) * (t > s) for f, s in [(523, 0), (659, .09), (784, .18), (1047, .27)]))
t = T(.7); salva('ko', np.sin(2 * np.pi * (240 * np.exp(-t * 2.2)) * t) * np.exp(-t * 4) + .2 * rng.normal(size=t.size) * np.exp(-t * 10))
t = T(1.0); n = np.convolve(rng.normal(size=t.size), np.ones(14) / 14, 'same'); salva('botto', n * np.exp(-t * 5) + .5 * np.sin(2 * np.pi * (90 * np.exp(-t * 3) + 30) * t) * np.exp(-t * 5))
t = T(.35); n = np.convolve(rng.normal(size=t.size), np.ones(5) / 5, 'same'); salva('carta', n * np.sin(np.pi * t / .35) ** 2)
t = T(1.6); salva('vittoria', sum(np.sin(2 * np.pi * f * np.maximum(0, t - s)) * np.exp(-np.maximum(0, t - s) * 3) * (t > s) for f, s in [(392, 0), (523, .16), (659, .32), (784, .48), (1047, .7)]))
t = T(1.6); salva('sconfitta', sum(np.sin(2 * np.pi * f * np.maximum(0, t - s)) * np.exp(-np.maximum(0, t - s) * 3) * (t > s) for f, s in [(392, 0), (349, .3), (311, .6), (233, .95)]))
