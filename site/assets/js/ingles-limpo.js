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

    D.limpo = { ligado: () => limpo, semMouse, preferencia, ESPERA, VOLTA };
})();
