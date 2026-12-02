/*
 * ingles-limpo.js — LEITURA LIMPA nos aparelhos sem mouse (celular, tablet, e-reader, TV).
 * Pedido do autor (2026-12-02): na leitura, os painéis de configuração saem da tela e ficam só o texto, a marcação e a narração; o toque na tela
 * traz os controles de volta.
 *
 * Como funciona:
 *  - Só em aparelho sem mouse (`(hover: hover) and (pointer: fine)` falso) e só enquanto a NARRAÇÃO está tocando. No computador nada muda.
 *  - Depois de 3,5 s sem o aluno tocar em nada, esconde: a barra de estudo, o botão Voltar, o status e o aviso (aqui, em ingles.css) e, pela mesma
 *    mensagem do teleprompter (`dd-lab-immersive`), o cabeçalho, o rodapé e o menu do site pai.
 *  - O PRIMEIRO TOQUE só traz os controles de volta (não pula a narração para a frase tocada). Com os controles na tela, o toque numa frase volta a
 *    ser "ouvir dali". Parada a narração, os controles ficam sempre à vista. Os controles somem de novo 4,5 s depois do último toque.
 *  - Qualquer tecla (controle remoto de TV, teclado) também traz os controles de volta.
 *  - O teleprompter já é tela limpa (tem o seu próprio modo imersivo); aqui não se mistura.
 *  - Preferência `dd-ingles-limpo` no aparelho: 'auto' (padrão), 'on' (sempre, mesmo com mouse) ou 'off' (nunca).
 *  Sem recurso opcional: se `matchMedia` não existir, os controles ficam sempre à vista (o jeito antigo).
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D || !D.on) return;
    const PREF = 'dd-ingles-limpo', ESPERA = 3500, VOLTA = 4500;
    let limpo = false, t = null, dicaVista = false;

    const preferencia = () => { try { const v = localStorage.getItem(PREF); return v === 'on' || v === 'off' ? v : 'auto'; } catch (e) { return 'auto'; } };
    function semMouse() {
        const p = preferencia();
        if (p !== 'auto') return p === 'on';
        try { return !!window.matchMedia && !window.matchMedia('(hover: hover) and (pointer: fine)').matches; } catch (e) { return false; }
    }
    const leitura = () => { const r = document.getElementById('lb-reader'); return !!(D.doc && r && !r.hidden); };
    const podeLimpar = () => semMouse() && D.tts && D.tts.playing && leitura() && D.state.mode !== 'tele';

    function dica() {
        if (dicaVista) return; dicaVista = true;
        const e = document.createElement('div'); e.className = 'lb-limpo-dica'; e.id = 'lb-limpo-dica'; e.setAttribute('role', 'status');
        e.textContent = D.tx('limpoDica') || ''; document.body.appendChild(e);
        setTimeout(() => { if (e.parentNode) e.parentNode.removeChild(e); }, 3000);
    }
    function ligar() {
        t = null;
        if (limpo || !podeLimpar()) return;
        limpo = true; document.body.classList.add('lb-limpo');
        D.postParent({ type: 'dd-lab-immersive', on: true });
        dica();
    }
    function desligar() {
        if (!limpo) return;
        limpo = false; document.body.classList.remove('lb-limpo');
        if (D.state.mode !== 'tele') D.postParent({ type: 'dd-lab-immersive', on: false });
    }
    function armar(ms) { clearTimeout(t); t = null; if (podeLimpar()) t = setTimeout(ligar, ms || ESPERA); }
    function parar() { clearTimeout(t); t = null; desligar(); }

    D.on('playstate', (e) => { if (e && e.playing) armar(); else parar(); });
    D.on('close', parar);
    D.on('mode', parar);
    D.on('open', () => armar());
    // o toque que traz os controles de volta é engolido: não pula a narração para a frase tocada
    document.addEventListener('click', (e) => {
        if (limpo) { e.preventDefault(); e.stopPropagation(); desligar(); armar(VOLTA); }
        else if (t) armar(VOLTA);                                            // tocar com os controles à vista adia o sumiço
    }, true);
    document.addEventListener('keydown', () => { if (limpo) desligar(); if (limpo || t || podeLimpar()) armar(VOLTA); }, true);

    /* o botão da preferência, em Configurações: Automática (padrão) · Sempre · Nunca */
    const TXT = {
        pt: { h: 'Leitura limpa (celular, tablet, e-reader, TV)', ajuda: 'Para que serve: enquanto a narração toca, os painéis saem da tela e ficam só o texto, a marcação e a narração; o toque na tela traz os controles de volta. "Automática" faz isso só em aparelhos sem mouse (no computador nada muda); "Sempre" faz em qualquer aparelho; "Nunca" mantém os controles sempre à vista.', auto: 'Automática', on: 'Sempre', off: 'Nunca' },
        en: { h: 'Clean reading (phone, tablet, e-reader, TV)', ajuda: 'What it is for: while the narration plays, the panels leave the screen and only the text, the highlighting and the narration remain; a tap brings the controls back. "Automatic" does this only on devices without a mouse (on a computer nothing changes); "Always" does it on any device; "Never" keeps the controls always visible.', auto: 'Automatic', on: 'Always', off: 'Never' }
    };
    function pintarCfg() {
        const box = document.getElementById('lb-limpo-cfg'); if (!box) return;
        const x = TXT[D.state.readLang] || TXT.pt, p = preferencia();
        box.querySelector('h2').textContent = x.h; box.querySelector('p').textContent = x.ajuda;
        box.querySelectorAll('button').forEach((b) => { b.textContent = x[b.dataset.v]; b.classList.toggle('on', b.dataset.v === p); b.setAttribute('aria-pressed', String(b.dataset.v === p)); });
    }
    (function montarCfg() {
        const cfg = document.getElementById('lb-pane-cfg'); if (!cfg || document.getElementById('lb-limpo-cfg')) return;
        const box = document.createElement('div'); box.id = 'lb-limpo-cfg';
        const h2 = document.createElement('h2'), ajuda = document.createElement('p'), linha = document.createElement('div');
        ajuda.className = 'lb-help'; linha.className = 'lb-eng-row'; linha.setAttribute('role', 'group');
        ['auto', 'on', 'off'].forEach((v) => {
            const b = document.createElement('button'); b.type = 'button'; b.className = 'lb-btn'; b.dataset.v = v;
            b.addEventListener('click', () => {
                try { if (v === 'auto') localStorage.removeItem(PREF); else localStorage.setItem(PREF, v); } catch (e) { /* sem armazenamento: vale só até recarregar */ }
                if (v === 'off') parar(); else armar();
                pintarCfg();
            });
            linha.append(b);
        });
        box.append(h2, ajuda, linha);
        const nota = document.getElementById('lb-note'); cfg.insertBefore(box, nota || null);
        pintarCfg();
    })();
    D.on('lang', pintarCfg);

    D.limpo = { ligado: () => limpo, semMouse, preferencia, ESPERA, VOLTA };
})();
