/*
 * ingles-personagens.js — PILOTO: vozes e cores por personagem na Primeira Noite de "Noites Brancas" (pedido do autor, 24/12/2026).
 * Quem fala em cada parágrafo foi marcado à mão (com apoio de IA, a revisar pelo autor); dentro do parágrafo, o que está entre aspas é
 * fala do personagem e o resto é narração. A narração é do próprio Sonhador, então usa a mesma voz dele.
 * API: DDLab.cast = { split(p, s, texto, idioma) -> [{a, b, role}] | null, voice(role, idioma) -> {voice, pitch} | null }
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D) return;
    const TITULO = 'Dostoevsky — White Nights', KEY = 'dd-personagens';
    // parágrafo -> quem fala (S = Sonhador, N = a moça; o nome Nástienka só aparece na Segunda Noite)
    const QUEM = { 15: 'S', 18: 'S', 39: 'N', 44: 'S' };
    for (let p = 19; p <= 38; p++) QUEM[p] = p % 2 ? 'N' : 'S';      // 19 a 38: alternam, começando por ela
    for (let p = 40; p <= 43; p++) QUEM[p] = p % 2 ? 'N' : 'S';
    for (let p = 45; p <= 58; p++) QUEM[p] = p % 2 ? 'N' : 'S';

    let on = true;
    try { on = localStorage.getItem(KEY) !== 'off'; } catch (e) { /* sem storage */ }
    const esteLivro = () => !!D.doc && D.doc.title === TITULO && !!D.doc.paras[15] && /^\s*["“]/.test(D.doc.paras[15].s[0]);
    const ativo = () => on && esteLivro();
    const aspas = (t) => (t.match(/["“”]/g) || []).length;

    function split(p, s, texto, idioma) {
        if (!ativo()) return null;
        const quem = QUEM[p];
        if (!quem) return [{ a: 0, b: texto.length, role: 'narr' }];
        let antes = 0;                                                  // aspas abertas nas frases anteriores do parágrafo
        for (let k = 0; k < s; k++) antes += aspas((idioma !== D.doc.lang && D.sentenceTr(p, k)) || D.doc.paras[p].s[k]);
        let dentro = antes % 2 === 1, a = 0;
        const out = [], juntar = (b) => {
            if (b <= a) return;
            const role = dentro ? quem : 'narr', ult = out[out.length - 1];
            if (ult && (ult.role === role || !/\p{L}|\p{N}/u.test(texto.slice(a, b)))) ult.b = b;
            else out.push({ a, b, role });
            a = b;
        };
        for (let i = 0; i < texto.length; i++) {
            if (!/["“”]/.test(texto[i])) continue;
            if (dentro) { while (/[,;:.!?…]/.test(texto[i + 1] || '')) i++; juntar(i + 1); dentro = false; } else { juntar(i); dentro = true; }     // a pontuação colada fica com a fala
        }
        juntar(texto.length);
        if (out.length > 1 && !/\p{L}|\p{N}/u.test(texto.slice(out[0].a, out[0].b))) { out[1].a = 0; out.shift(); }
        return out;
    }

    const PREF = {                                                      // primeira voz que existir no aparelho
        pt: { S: [/Daniel/], N: [/Maria/, /Francisca/] },
        en: { S: [/UK English Male/, /Guy|David|Ryan/], N: [/US English/, /Zira|Jenny|Aria|UK English Female/] }
    };
    function voice(role, idioma) {
        if (!role || !window.speechSynthesis) return null;
        const vs = speechSynthesis.getVoices().filter((v) => v.lang.toLowerCase().indexOf(idioma) === 0);
        const busca = (lista) => lista.reduce((achada, re) => achada || vs.find((v) => re.test(v.name)), null);
        const dele = busca(PREF[idioma].S), dela = busca(PREF[idioma].N);
        if (role === 'N') return { voice: dela, pitch: dela && dela !== dele ? 1 : 1.3 };
        return { voice: dele, pitch: role === 'S' ? 1.12 : 1 };          // a fala dele é a mesma voz da narração, um pouco diferente no tom
    }
    D.cast = { split, voice };

    /* ------------------------------------------------------------------ cores, nomes e botão */
    const css = document.createElement('style');
    css.textContent = '#lb-text [data-quem]{border-left:4px solid var(--quem);padding-left:12px;color:var(--quem)}' +
        '#lb-text [data-quem]::before{content:attr(data-nome);display:block;font-size:.65em;letter-spacing:.08em;text-transform:uppercase;font-weight:700}' +
        '[data-quem="S"]{--quem:#2f6fb0}[data-quem="N"]{--quem:#a8385f}' +
        'body[data-falando="S"] #lb-tele-line{color:#6aaae8}body[data-falando="N"] #lb-tele-line{color:#e8789c}' +
        '#lb-quem{text-align:center;font-weight:700;letter-spacing:.1em;text-transform:uppercase;min-height:1.4em}' +
        '#lb-elenco{margin:8px 0;min-height:44px;padding:0 14px;font:inherit;background:transparent;color:inherit;border:1.5px solid currentColor;cursor:pointer}';
    document.head.appendChild(css);
    const nome = (r) => { const en = D.state.readLang === 'en'; return r === 'N' ? (en ? 'The girl' : 'A moça') : r === 'S' ? (en ? 'Dreamer' : 'Sonhador') : ''; };

    const botao = document.createElement('button');
    botao.type = 'button'; botao.id = 'lb-elenco';
    const texto = D.$('lb-text');
    texto.parentNode.insertBefore(botao, texto);

    function pintar() {
        const livro = esteLivro();
        botao.hidden = !livro;
        botao.textContent = (D.state.readLang === 'en' ? 'Character voices (First Night, pilot): ' : 'Vozes dos personagens (Primeira Noite, piloto): ') +
            (on ? (D.state.readLang === 'en' ? 'on' : 'ligadas') : (D.state.readLang === 'en' ? 'off' : 'desligadas'));
        botao.setAttribute('aria-pressed', String(on));
        Array.from(texto.children).forEach((el, i) => {
            if (livro && on && QUEM[i]) { el.dataset.quem = QUEM[i]; el.dataset.nome = nome(QUEM[i]); } else { delete el.dataset.quem; delete el.dataset.nome; }
        });
        if (!ativo()) falando('');
    }
    function falando(role) {
        const r = role === 'narr' ? '' : role;
        if (r) document.body.dataset.falando = r; else delete document.body.dataset.falando;
        const sub = D.$('lb-tele-sub');
        if (!sub) return;
        let tag = D.$('lb-quem');
        if (!tag) { tag = document.createElement('div'); tag.id = 'lb-quem'; sub.parentNode.insertBefore(tag, sub); }
        tag.textContent = r ? nome(r) : ''; tag.hidden = !ativo();
    }
    botao.addEventListener('click', () => {
        on = !on;
        try { localStorage.setItem(KEY, on ? 'on' : 'off'); } catch (e) { /* sem storage */ }
        const m = D.tts.playing && D.tts.mark; if (m) D.stopTts();
        pintar(); if (m) D.startTts(m.p, m.s);
    });
    D.on('open', () => setTimeout(pintar, 60));
    D.on('lang', () => setTimeout(pintar, 60));
    D.on('close', () => { botao.hidden = true; falando(''); });
    D.on('role', (ev) => falando(ev.role));
    D.on('stop', () => falando(''));
    pintar();
})();
