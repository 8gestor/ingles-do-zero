/*
 * limpo.js — LEITURA LIMPA nos aparelhos sem mouse (celular, tablet, e-reader, TV) (docs/10, seção 14; pedido do autor em 2026-12-02).
 * Na leitura, os painéis saem da tela e ficam só o texto, a marcação e a narração; o toque na tela traz os controles de volta.
 * Mesma regra do app de hoje (`ingles-limpo.js`):
 *  - só em aparelho sem mouse (`(hover: hover) and (pointer: fine)` falso) e só enquanto a NARRAÇÃO toca; no computador nada muda;
 *  - 3,5 s sem tocar em nada: os painéis somem; o PRIMEIRO TOQUE só traz os controles de volta (não pula a narração para a frase tocada);
 *  - com os controles na tela eles somem de novo 4,5 s depois do último toque; parada a narração, ficam sempre à vista;
 *  - qualquer tecla (controle remoto, teclado) também traz os controles de volta;
 *  - preferência `dd-ingles-limpo` (a mesma do app de hoje): 'auto' (padrão), 'on' ou 'off'.
 *  Sem recurso opcional: se `matchMedia` não existir, os controles ficam sempre à vista.
 *
 *   criar({ tocando, ocupado, pref, semMouse, raiz, classe, doc, dica, aoMudar }) -> { armar, parar, ligado, destruir }
 *     tocando()   true enquanto a narração toca        ocupado()  true se algo impede de limpar (ex.: a folha de notas aberta)
 *     pref()      'auto' | 'on' | 'off'                semMouse() (opcional) decide se o aparelho não tem mouse; padrão: matchMedia
 *     raiz        elemento que recebe a classe (padrão: o body)     classe  nome da classe (padrão: `lei-limpo`)
 *     dica        texto curto mostrado uma vez, por 3 s, na primeira vez que os painéis somem
 */
App.define('limpo', [], function () {
    'use strict';
    const ESPERA = 3500, VOLTA = 4500;

    function criar(o) {
        const doc = o.doc || document, raiz = o.raiz || doc.body, classe = o.classe || 'lei-limpo';
        const pref = o.pref || (() => 'auto');
        const detectar = o.semMouse || (() => { try { return !!window.matchMedia && !window.matchMedia('(hover: hover) and (pointer: fine)').matches; } catch (e) { return false; } });
        let ligado = false, t = null, vivo = true, dicaVista = false;
        const semMouse = () => { const p = pref(); return p === 'on' ? true : p === 'off' ? false : detectar(); };
        const pode = () => vivo && semMouse() && !!o.tocando() && !(o.ocupado && o.ocupado());

        function dica() {
            if (dicaVista || !o.dica) return; dicaVista = true;
            const e = doc.createElement('div'); e.className = 'lei-dica'; e.id = 'lei-dica'; e.setAttribute('role', 'status'); e.textContent = o.dica; doc.body.appendChild(e);
            setTimeout(() => { if (e.parentNode) e.parentNode.removeChild(e); }, 3000);
        }
        function ligar() { t = null; if (ligado || !pode()) return; ligado = true; raiz.classList.add(classe); if (o.aoMudar) o.aoMudar(true); dica(); }
        function desligar() { if (!ligado) return; ligado = false; raiz.classList.remove(classe); if (o.aoMudar) o.aoMudar(false); }
        function armar(ms) { clearTimeout(t); t = null; if (pode()) t = setTimeout(ligar, ms || ESPERA); }
        function parar() { clearTimeout(t); t = null; desligar(); }
        // o toque que traz os controles de volta é engolido: não pula a narração para a frase tocada
        const aoClicar = (e) => { if (ligado) { e.preventDefault(); e.stopPropagation(); desligar(); armar(VOLTA); } else if (t) armar(VOLTA); };
        const aoTecla = () => { if (ligado) desligar(); if (ligado || t || pode()) armar(VOLTA); };
        doc.addEventListener('click', aoClicar, true); doc.addEventListener('keydown', aoTecla, true);
        return { armar, parar, ligado: () => ligado, semMouse, destruir() { vivo = false; parar(); doc.removeEventListener('click', aoClicar, true); doc.removeEventListener('keydown', aoTecla, true); } };
    }
    return { criar, ESPERA, VOLTA };
});
