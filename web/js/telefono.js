// Pagina del telefono: la plancia personale di un Gearloc. Legge lo stato pubblicato dal tavolo
// (toomanybones/rooms/<codice>/game) e risponde con gli atti: voti, carte, dadi, mosse.
// Prova senza rete: telefono.html?prova=<file json>&io=<posto>
import { creaRete, RADICE } from './rete.js';

const q = new URLSearchParams(location.search);
const codice = String(q.get('s') || '').toUpperCase().replace(/[^A-Z]/g, '');
const $ = (id) => document.getElementById(id);
let rete = null, stato = null, posti = {}, mio = -1, vista = 'gioca', scelti = [], ultima = -1, risposto = -1, comuni = {}, comuniU = {}, online = true;
const X = [192, 500, 802, 1112].map((v) => v / 16), Y = [285, 585, 880, 1176].map((v) => v / 14.19);
const UX = [432, 718, 1000, 1284].map((v) => v / 17), UY = [434, 716, 995, 1280].map((v) => v / 14.96), UL = [[186, 571], [1532, 575], [186, 852], [1532, 857], [186, 1134], [1532, 1138]].map((v) => [v[0] / 17, v[1] / 14.96]);
const posto = (p) => { const [x, y] = !stato.S.batt?.terr ? [X[p % 4], Y[p >> 2]] : p < 16 ? [UX[p % 4], UY[p >> 2]] : UL[p - 16]; return `left:${x}%;top:${y}%`; };
const NOMI = { gioca: 'Gioca', plancia: 'Plancia', tappeto: 'Tappeto', diario: 'Diario' };
const esc = (t) => String(t ?? '').replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// una faccia di dado: ["att1"] oppure ["boomer", numero, faccia]
function faccia(f, l = 64) {
  let img, x, y, righe;
  if (f.length === 1) {
    const n = { att: 'att2', dif: 'dif2' }[f[0]] || f[0];
    const c = comuni[n] || comuniU[n] || [0, 0]; img = comuni[n] ? 'comuni' : 'comuni_u'; x = c[0]; y = c[1]; righe = 12;
  } else { img = f[0]; x = f[2]; y = f[1] - 1; righe = 6; }
  return `<span class="f" style="width:${l}px;height:${l}px;border-radius:${l * 0.18}px;background-image:url(img/facce/${img}.webp);background-size:${righe * l}px auto;background-position:${-x * l}px ${-y * l}px"></span>`;
}
function bott(b, k = -1, luce = false) {
  const t = b.chiuso ? 'Tesoro chiuso' : b.ossa ? `Piano di riserva: ${b.ossa} Ossa` : b.usi === 1 ? 'Un solo uso' : b.usi > 1 ? `Ancora ${b.usi} usi` : 'Permanente';
  return `<div class="bott ${b.chiuso ? 'chiuso' : ''} ${luce ? 'luce' : ''}" data-b="${k}" style="background-image:url(img/carte/${b.img}.webp)"><b>${esc(b.nome)}</b>${b.chiuso ? '' : `<i>${t}</i>`}<span>${esc(b.testo)}</span></div>`;
}

async function avvia() {
  comuni = await (await fetch('img/facce/comuni.json')).json();
  comuniU = await (await fetch('img/facce/comuni_u.json')).json();
  if (q.get('prova')) {
    stato = await (await fetch(q.get('prova'))).json(); mio = Number(q.get('io') || 0); vista = q.get('vista') || 'gioca';
    disegna(); return;
  }
  if (!codice) { ingresso('<p class="err">Manca il codice della stanza: inquadra di nuovo il QR sul tavolo.</p>'); return; }
  try { rete = creaRete(); await rete.init(); } catch (e) { ingresso(`<p class="err">Non riesco a collegarmi: ${esc(e?.message || e)}</p>`); return; }
  const host = await rete.get(`${RADICE}/${codice}/host`);
  if (!host) { ingresso(`<p class="err">La stanza ${esc(codice)} non esiste, o la partita è finita.</p>`); return; }
  rete.on(`${RADICE}/${codice}/seats`, (v) => {
    posti = v || {};
    if (mio < 0) for (const k of Object.keys(posti)) if (posti[k]?.uid === rete.uid) mio = Number(k);
    if (mio >= 0 && posti[mio]?.uid !== rete.uid) mio = -1;
    disegna();
  });
  rete.on(`${RADICE}/${codice}/game`, (v) => { if (!v?.d) return; try { stato = JSON.parse(v.d); } catch (e) { return; } disegna(); });
  rete.onConnessione = (ok) => { online = ok; avviso(); };
}
function ingresso(h) { $('app').style.display = 'none'; $('ingresso').style.display = 'block'; $('ing').innerHTML = h; }

function scegliPosto() {
  if (!stato) { ingresso('<p>Stanza trovata. Aspetto il tavolo...</p>'); return; }
  if ($('nome') && $('ing').dataset.p === JSON.stringify(posti)) return;
  const nome = $('nome')?.value ?? leggi('tmb_nome');
  let h = `<h2>Stanza ${esc(codice)}</h2><p>Come ti chiami?</p><p style="margin:8px 0"><input id="nome" maxlength="18" value="${esc(nome)}"></p><p>Chi vuoi essere?</p>`;
  for (const k of stato.remoti || []) {
    const e = stato.S.eroi[k], p = posti[k];
    h += `<button class="posto" data-k="${k}" ${p ? 'disabled' : ''}><img src="img/chip/${e.id}.webp"><div>${esc(e.nome)}<small>${p ? 'Preso da ' + esc(p.name) : esc(e.ruolo)}</small></div></button>`;
  }
  ingresso(h);
  $('ing').dataset.p = JSON.stringify(posti);
  for (const b of $('ing').querySelectorAll('.posto')) b.onclick = async () => {
    const n = $('nome').value.trim() || stato.S.eroi[b.dataset.k].nome; scrivi('tmb_nome', n);
    try {
      await rete.set(`${RADICE}/${codice}/seats/${b.dataset.k}`, { uid: rete.uid, name: n });
      rete.set(`${RADICE}/${codice}/members/${rete.uid}`, true).catch(() => {});
      mio = Number(b.dataset.k); disegna();
    } catch (e) { b.disabled = true; }
  };
}
function leggi(k) { try { return localStorage.getItem(k) || ''; } catch (e) { return ''; } }
function scrivi(k, v) { try { localStorage.setItem(k, v); } catch (e) { /* ok */ } }

const domanda = () => { const r = stato?.req; return r && r.n !== risposto && (r.chi === mio || (r.chi < 0 && r.voti?.[mio] === undefined)) ? r : null; };
function rispondi(ris) {
  const r = domanda(); if (!r) return;
  risposto = r.n; scelti = []; $('zoom').style.display = 'none';
  if (navigator.vibrate) navigator.vibrate(25);
  if (rete) rete.push(`${RADICE}/${codice}/acts`, { s: mio, k: 'r', v: JSON.stringify({ n: r.n, ris }) }).catch(() => { risposto = -1; disegna(); });
  else console.log('risposta', JSON.stringify(ris));
  disegna();
}

function avviso() {
  const a = $('avviso'), r = domanda();
  a.className = r ? 'mio' : '';
  if (!online) a.textContent = 'Connessione persa, riprovo...';
  else if (stato.lobby) a.textContent = 'Aspettiamo che il tavolo dia il via';
  else if (stato.S.esito) a.textContent = stato.S.esito === 'vinta' ? 'Avventura vinta!' : 'Avventura persa';
  else if (r) a.textContent = r.chi < 0 ? 'Si vota!' : 'Tocca a te';
  else if (stato.req && stato.req.chi >= 0 && stato.req.chi !== mio) a.textContent = `Tocca a ${stato.S.eroi[stato.req.chi].nome}`;
  else a.textContent = stato.req && stato.req.chi < 0 ? 'Voto inviato, aspettiamo gli altri' : 'Guarda il tavolo...';
}

function disegna() {
  if (mio < 0) { scegliPosto(); return; }
  if (!stato) { ingresso('<p>Aspetto il tavolo...</p>'); return; }
  $('ingresso').style.display = 'none'; $('app').style.display = 'flex';
  const e = stato.S.eroi[mio], r = domanda();
  if (r && r.n !== ultima) { ultima = r.n; scelti = []; vista = 'gioca'; if (navigator.vibrate) navigator.vibrate(40); $('corpo').scrollTop = 0; }
  $('testa').innerHTML = `<img src="img/chip/${e.id}${e.piu ? '1' : ''}.webp"><div class="n"><b>${esc(e.nome)}</b><span>${stato.lobby ? esc(e.ruolo) : `Giorno ${stato.S.giorno} di ${stato.S.giorni}, Progressi ${stato.S.prog} su ${stato.S.serve}, ${esc(stato.S.tirnome)}`}</span></div>${stato.lobby ? '' : `<div class="pf">${e.hp}<small>su ${e.mx}</small></div>`}`;
  avviso();
  $('schede').innerHTML = Object.keys(NOMI).map((k) => `<button data-v="${k}" class="${vista === k ? 'on' : ''}">${NOMI[k]}${k === 'gioca' && r && vista !== k ? '<span class="p"></span>' : ''}</button>`).join('');
  for (const b of $('schede').children) b.onclick = () => { vista = b.dataset.v; disegna(); };
  const c = $('corpo');
  if (stato.lobby) { c.innerHTML = `<div class="foglio"><h2>Sei ${esc(e.nome)}</h2><p>Sei dentro. Quando il tavolo comincia, qui compaiono i tuoi dadi, le carte e le votazioni.</p></div>`; return; }
  ({ gioca, plancia, tappeto, diario }[vista])(c, e, r);
}

function gioca(c, e, r) {
  const S = stato.S;
  if (!r) {
    let h = '';
    if (S.batt) h += campo([], null);
    else if (S.inc) h += `<div class="foglio"><h2>${esc(S.inc.n)}</h2><p>${esc(S.inc.s)}</p></div>`;
    h += `<div class="foglio diario"><h3>Che cosa succede</h3>${S.diario.slice(-6).reverse().map((t) => `<div>${esc(t)}</div>`).join('')}</div>`;
    c.innerHTML = h; return;
  }
  let h = '';
  const o = r.opz;
  if (r.k === 'incontro') {
    h += `<div class="foglio"><h2>${esc(S.inc.n)}</h2><p>${esc(S.inc.s)}</p></div>`;
    o.forEach((x, k) => {
      const v = Object.keys(r.voti || {}).filter((z) => r.voti[z] === k && z >= 0);
      h += `<div class="carta" data-k="${k}"><img class="k" src="img/icone/${x.batt ? 'spade' : 'ragno'}.webp"><div class="t">${x.batt ? 'Battaglia' : 'Senza battaglia'}</div><h2>${esc(x.t)}</h2><p>${esc(x.s || '')}</p>${v.length ? `<div class="v">${v.map((z) => `<img src="img/chip/${S.eroi[z].id}.webp">`).join('')}</div>` : ''}</div>`;
    });
  } else {
    h += `<div class="foglio"><h3>${esc(r.titolo)}</h3>${r.testo ? `<p>${esc(r.testo)}</p>` : ''}${r.k === 'dadi' ? `<p>Ogni dado costa 1 Destrezza: ne puoi tirare ${r.max}.</p>` : ''}</div>`;
    const conPos = o.some((x) => x.pos !== undefined || x.u !== undefined);
    if (S.batt && (conPos || r.k === 'dadi')) h += campo(o, r);
    if (r.max > 1 || r.k === 'dadi') {
      h += '<div class="dadi">';
      o.forEach((x, k) => { h += x.f ? `<div class="d ${scelti.includes(k) ? 'sel' : ''}" data-m="${k}">${faccia(x.f)}<small>${esc(x.t)}</small></div>` : `<button class="${scelti.includes(k) ? 'sel' : ''}" data-m="${k}">${esc(x.t)}</button>`; });
      h += `</div><button class="oro" id="ok" style="width:100%;font-size:26px" ${scelti.length < r.min ? 'disabled' : ''}>${r.k === 'dadi' ? 'Tira!' : 'Conferma'} (${scelti.length})</button>`;
    } else if (o.some((x) => x.b) && !['turno', 'risolvi', 'recupero'].includes(r.k)) {
      h += '<div class="griglia2">';
      o.forEach((x, k) => { h += x.b ? bott(x.b, k, true) : `<button data-k="${k}">${esc(x.t)}</button>`; });
      h += '</div>';
    } else {
      h += '<div class="opz">';
      o.forEach((x, k) => {
        if (x.pos !== undefined && S.batt) return;
        let im = '';
        const st = r.k === 'addestra' && { Salute: '#b3261c', Destrezza: '#3f8f3a', Attacco: '#6c727a', Difesa: '#c98a1c' }[x.t];
        if (st) im = `<span class="f" style="width:54px;height:54px;background:${st};color:#fff;font:30px/54px Boogaloo;text-align:center">+1</span>`;
        else if (x.f) im = faccia(x.f, 54);
        else if (x.a === 'attacco' || x.a === 'lancia') im = faccia(['att'], 54);
        else if (x.eroe !== undefined) im = `<img class="c" src="img/chip/${S.eroi[x.eroe].id}.webp">`;
        else if (x.u !== undefined && S.batt) { const u = S.batt.u.find((z) => z.id === x.u); if (u) im = `<img class="c" src="img/chip/${u.chip}.webp">`; } else if (x.nem) im = `<img class="c" src="img/chip/${x.nem}.webp">`;
        h += `<button data-k="${k}" class="${x.a === 'attacco' || x.a === 'lancia' ? 'oro' : x.a === 'fine' ? 'rosso' : ''}">${im}<div>${esc(x.t)}${x.s ? `<small>${esc(x.s)}</small>` : ''}</div></button>`;
      });
      h += '</div>';
    }
  }
  c.innerHTML = h;
  for (const b of c.querySelectorAll('[data-k]')) b.onclick = () => rispondi([Number(b.dataset.k)]);
  for (const b of c.querySelectorAll('.bott')) b.onclick = () => rispondi([Number(b.dataset.b)]);
  for (const b of c.querySelectorAll('[data-m]')) b.onclick = () => {
    const k = Number(b.dataset.m);
    if (scelti.includes(k)) scelti = scelti.filter((z) => z !== k); else if (scelti.length < r.max) scelti.push(k);
    disegna();
  };
  if ($('ok')) $('ok').onclick = () => rispondi(scelti.slice());
}

function campo(o, r) {
  const B = stato.S.batt; let h = `<div class="campo" ${B.terr ? `style="background-image:url(img/mat/tappeto_${B.terr}.webp);aspect-ratio:1700/1496"` : ''}>`;
  (B.rel || []).forEach((p, i) => { h += `<div class="u" style="${posto(p)}"><img style="opacity:.95" src="img/chip/relitto${1 + i % 4}.webp"></div>`; });
  for (const u of B.u) h += `<div class="u ${u.id === B.ora ? 'ora' : ''}" style="${posto(u.pos)}"><img src="img/chip/${u.chip}.webp"><b>${u.hp}</b></div>`;
  if (r && r.k !== 'dadi') o.forEach((x, k) => {
    const u = x.u !== undefined ? B.u.find((z) => z.id === x.u) : null, p = x.pos ?? u?.pos;
    if (p !== undefined) h += `<div class="z ${u && u.l === 'n' ? 'n' : ''}" data-k="${k}" style="${posto(p)}"></div>`;
  });
  for (const p of B.bot || []) h += `<div class="seg" style="${posto(p)}">${faccia(['bott4'], 24)}</div>`;
  for (const p of B.bom || []) h += `<div class="seg" style="${posto(p)}">${faccia(['goblin_queen_bomba4'], 24)}</div>`;
  return h + '</div>';
}

function plancia(c, e, r) {
  const u = {};
  if (r) r.opz.forEach((x, k) => { if (x.b) u[x.b.img] = k; });
  c.innerHTML = `<div class="st"><div style="background:#b3261c">Salute<b>${e.mx}</b></div><div style="background:#3f8f3a">Destrezza<b>${e.des}</b></div><div style="background:#6c727a">Attacco<b>${e.att}</b></div><div style="background:#c98a1c">Difesa<b>${e.dif}</b></div></div>`
    + (e.attivi.length ? `<div class="foglio"><h3>Spazi Attivi e Bloccati</h3><div class="fila">${e.attivi.map((f) => faccia(f, 54)).join('')}</div></div>` : '')
    + `<div class="foglio"><h3>Dadi pronti</h3><div class="fila">${e.pronti.map((n) => faccia([e.id, n, e.facce?.[n] ?? 5], 54)).join('') || 'Nessuno'}</div>${e.fermi.length ? `<h3 style="margin-top:10px">Esauriti</h3><div class="fila" style="opacity:.45">${e.fermi.map((n) => faccia([e.id, n, e.facce?.[n] ?? 5], 44)).join('')}</div>` : ''}<p style="margin-top:8px">Ossa nel Piano di riserva: ${e.ossa}</p>${e.nota ? `<p>${esc(e.nota)}</p>` : ''}</div>`
    + (e.bottini.length ? `<div class="griglia2">${e.bottini.map((b, k) => bott(b, k, u[b.img] !== undefined)).join('')}</div>` : '<div class="foglio"><p>Non hai bottini.</p></div>');
  for (const b of c.querySelectorAll('.bott')) b.onclick = () => {
    const x = e.bottini[Number(b.dataset.b)], z = $('zoom'); z.style.display = 'flex';
    z.innerHTML = bott(x) + (u[x.img] !== undefined ? `<button class="oro" id="usa" style="font-size:24px">${esc(r.opz[u[x.img]].t)}</button>` : '');
    if ($('usa')) $('usa').onclick = (ev) => { ev.stopPropagation(); rispondi([u[x.img]]); };
  };
}
function tappeto(c) {
  const S = stato.S;
  c.innerHTML = (S.batt ? campo([], null) + `<div class="foglio"><h3>Round ${S.batt.round}${S.batt.fila ? `, ${S.batt.fila} in Fila` : ''}</h3>${S.batt.u.map((u) => `<p><b>${esc(u.nome)}</b>: ${u.hp} PF${u.dif ? `, Difesa ${u.dif}` : ''}${u.eff.length ? `, ${esc(u.eff.join(', '))}` : ''}</p>`).join('')}</div>` : '<div class="foglio"><p>Nessuna battaglia in corso.</p></div>')
    + `<div class="foglio"><h3>Il Gruppo</h3>${S.eroi.map((e) => `<p><b>${esc(e.nome)}</b>: ${e.hp} PF su ${e.mx}, Destrezza ${e.des}, Attacco ${e.att}, Difesa ${e.dif}</p>`).join('')}</div>`;
}
function diario(c) { c.innerHTML = `<div class="foglio diario"><h3>Diario</h3>${stato.S.diario.slice().reverse().map((t) => `<div>${esc(t)}</div>`).join('')}</div>`; }
$('zoom').onclick = () => { $('zoom').style.display = 'none'; };
avvia();
