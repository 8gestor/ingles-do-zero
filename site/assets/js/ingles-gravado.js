/*
 * ingles-gravado.js — narração GRAVADA da Primeira Noite de "Noites Brancas" (25/12/2026).
 *
 * - Um MP3 por frase em assets/audio/noites-brancas/, gerado de antemão com voz sintética (Kokoro): Dora em português, Michael em inglês.
 * - Só o arquivo da frase falada é baixado. Nada do aparelho é enviado.
 * - A frase é procurada pelo TEXTO exato: se a tradução do aparelho for outra, ou o trecho não foi gravado, segue a voz de sempre.
 * - Encaixa-se no núcleo por DDLab.gravado = { tem, speak, stop }. Pode ser desligada em Configurações.
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D) return;
    const SLUG = 'dostoievski-noites-brancas', KEY = 'dd-gravado';
    const BASE = window.DD_GRAVADO_BASE || 'assets/audio/noites-brancas/';
    let ligada = true;
    try { ligada = localStorage.getItem(KEY) !== 'off'; } catch (e) { /* sem storage */ }

    const doLivro = () => !!(ligada && D.doc && D.doc.x && D.doc.x.roteiro === SLUG);
    let indice = null, pedindo = null;
    function carregar() {
        if (indice) return Promise.resolve(indice);
        if (!pedindo) pedindo = fetch(BASE + 'indice.json').then((r) => { if (!r.ok) throw new Error('índice ' + r.status); return r.json(); })
            .then((j) => (indice = j)).catch((e) => { pedindo = null; console.warn('[narração gravada]', e); return null; });
        return pedindo;
    }
    const achar = (text, lang) => (indice && indice[lang] && Object.prototype.hasOwnProperty.call(indice[lang], text) ? indice[lang][text] : null);
    const tem = (text, lang) => doLivro() && !!achar(text, lang);

    // um só elemento de áudio: alguns navegadores (iPhone) só deixam tocar o que já tocou depois de um toque
    const audio = new Audio();
    audio.preservesPitch = true;
    let tok = 0, fim = null, timer = 0, ultima = null;
    function parar() {
        tok++; clearInterval(timer);
        audio.onended = audio.onerror = null; audio.pause();
        if (fim) { const f = fim; fim = null; f('cancel'); }
    }
    const PW = { ',': 4, ';': 4, ':': 4, '—': 4, '–': 4, '.': 8, '!': 8, '?': 8, '…': 8 };      // peso das pausas, como no núcleo

    // Devolve 'end', 'cancel' ou 'fallback' (não há gravação deste texto: quem chamou usa a voz de sempre)
    async function speak(text, lang, rate, onProg) {
        if (!doLivro()) return 'fallback';
        const my = ++tok;
        if (!(await carregar())) return 'fallback';
        if (my !== tok) return 'cancel';
        // trocou a velocidade no meio da frase: o núcleo pede só o resto dela, e a gravação continua do mesmo ponto
        let frase = text, achado = achar(text, lang), pulo = 0;
        if (!achado && ultima && ultima.lang === lang && ultima.text.length > text.length && ultima.text.endsWith(text)) {
            frase = ultima.text; achado = achar(frase, lang); pulo = frase.length - text.length;
        }
        if (!achado) return 'fallback';
        ultima = { text: frase, lang };
        const [nome, fala] = achado;
        const cum = new Float32Array(frase.length + 1);
        for (let i = 0; i < frase.length; i++) cum[i + 1] = cum[i] + 1 + (PW[frase[i]] || 0);
        const WT = cum[frase.length];
        return new Promise((res) => {
            fim = res;
            const acabar = (r) => { clearInterval(timer); audio.onended = audio.onerror = null; if (fim === res) fim = null; res(r); };
            audio.src = BASE + nome + '.mp3';
            audio.playbackRate = audio.defaultPlaybackRate = rate || 1;
            if (pulo) audio.currentTime = cum[pulo] / WT * fala;
            audio.onended = () => acabar('end');
            audio.onerror = () => acabar('fallback');
            clearInterval(timer);
            timer = setInterval(() => {
                if (!onProg || audio.paused) return;
                const alvo = Math.min(1, audio.currentTime / fala) * WT - 0.01;
                let lo = 0, hi = frase.length - 1;
                while (lo < hi) { const mid = (lo + hi) >> 1; if (cum[mid + 1] > alvo) hi = mid; else lo = mid + 1; }
                onProg(Math.max(0, lo - pulo), text.length);
            }, 40);
            audio.play().catch(() => { if (my === tok) acabar('fallback'); });
        });
    }
    D.gravado = { tem, speak, stop: parar };
    D.on('open', () => { if (doLivro()) carregar(); });
    D.on('stop', parar);
    D.on('restartspeech', parar);
    // deixa o índice e a frase seguinte no cache do navegador, para não haver espera entre uma e outra
    D.on('sentence', async ({ p, s }) => {
        const doc = D.doc, lang = D.state.audioLang;
        if (!doLivro() || !(await carregar()) || D.doc !== doc) return;
        let pp = p, ss = s + 1;
        if (pp < doc.paras.length && ss >= doc.paras[pp].s.length) { pp++; ss = 0; }
        if (pp >= doc.paras.length) return;
        const txt = lang === doc.lang ? doc.paras[pp].s[ss] : (doc.tr[pp] && doc.tr[pp][ss]);
        const a = txt && achar(txt, lang);
        if (a) fetch(BASE + a[0] + '.mp3').catch(() => {});
    });

    /* ------------------------------------------------------------------ liga/desliga, junto da voz neural */
    const T = {
        pt: { h: 'NARRAÇÃO GRAVADA', nota: 'A Primeira Noite de "Noites Brancas" já vem narrada, com voz sintética de inteligência artificial (Kokoro): Dora em português e Michael em inglês. Não precisa baixar voz. Ligada, ela vale no lugar das vozes dos personagens nesse trecho. No resto do texto vale a voz de sempre.', on: 'Ativar', off: 'Desativar', ativa: '★ Ativa', parada: 'Desativada' },
        en: { h: 'RECORDED NARRATION', nota: 'The First Night of "White Nights" comes already narrated, with a synthetic AI voice (Kokoro): Dora in Portuguese and Michael in English. No voice download needed. While on, it replaces the character voices in that part. The rest of the text uses your usual voice.', on: 'Enable', off: 'Disable', ativa: '★ On', parada: 'Off' }
    };
    const box = document.createElement('div'); box.id = 'lb-gravado';
    const ancora = D.$('lb-neural') || D.$('lb-voice');
    if (ancora && ancora.parentNode) ancora.parentNode.insertBefore(box, ancora.nextSibling);
    function pintar() {
        const x = T[D.state.readLang] || T.pt;
        const h = document.createElement('h3'); h.className = 'lb-group'; h.textContent = x.h;
        const n = document.createElement('p'); n.className = 'lb-note'; n.textContent = x.nota;
        const linha = document.createElement('div'); linha.className = 'lb-eng-row';
        const st = document.createElement('span'); st.className = 'lb-eng-st'; st.textContent = ligada ? x.ativa : x.parada;
        const b = document.createElement('button'); b.type = 'button'; b.className = 'lb-btn'; b.textContent = ligada ? x.off : x.on;
        b.onclick = () => { parar(); ligada = !ligada; try { localStorage.setItem(KEY, ligada ? 'on' : 'off'); } catch (e) { /* ignora */ } pintar(); };
        linha.append(st, b);
        box.textContent = ''; box.append(h, n, linha);
    }
    D.on('lang', pintar);
    pintar();
    window.__ddGravado = { get audio() { return audio; }, get indice() { return indice; }, carregar };
})();
