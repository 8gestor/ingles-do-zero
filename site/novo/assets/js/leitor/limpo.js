/*
 * limpo.js — LEITURA LIMPA em TODOS os aparelhos (docs/10, seção 14; pedido do autor em 2026-12-02): "no momento da leitura os painéis superiores e
 * inferiores se recolhem e só retornam quando eu tocar a tela ou mexer o mouse, independente da configuração de escuta e leitura".
 * Mesma regra do app de hoje (`ingles-limpo.js`):
 *  - enquanto a NARRAÇÃO toca (em qualquer combinação de Ler/Ouvir), 3,5 s sem mexer em nada: os painéis somem; o ponteiro do mouse some junto;
 *  - VOLTAM ao mexer o mouse (só movimento de verdade, de 4 px ou mais: o navegador dispara "mover" de mentira quando o layout muda sob o
 *    ponteiro parado), ao tocar na tela ou ao apertar uma tecla; somem de novo 3,5 s depois do último gesto; parada a narração, ficam à vista;
 *  - o primeiro TOQUE só traz os controles de volta e não pula a narração (o clique é engolido); com o mouse o movimento já os trouxe antes do
 *    clique, que segue normal; arrastar o dedo para rolar o texto não os traz;
 *  - preferência `dd-ingles-limpo` (a mesma do app de hoje): 'auto' (padrão, ligada em todo aparelho) ou 'off'; o valor antigo 'on' vale como 'auto'.
 *
 *   criar({ tocando, ocupado, pref, raiz, classe, doc, dica, aoMudar }) -> { armar, parar, ligado, ativo, destruir }
 *     tocando()   true enquanto a narração toca        ocupado()  true se algo impede de limpar (ex.: a folha de notas aberta)
 *     pref()      'auto' | 'on' | 'off'                raiz  elemento que recebe a classe (padrão: o body)     classe  (padrão: `lei-limpo`)
 *     dica        texto curto mostrado uma vez, por 3 s, na primeira vez que os painéis somem
 */
App.define('limpo', [], function () {
    'use strict';
    const ESPERA = 3500, VOLTA = 3500, MOVE_MIN = 4;

    function criar(o) {
        const doc = o.doc || document, raiz = o.raiz || doc.body, classe = o.classe || 'lei-limpo';
        const pref = o.pref || (() => 'auto');
        let ligado = false, t = null, vivo = true, dicaVista = false, ultX = -1, ultY = -1;
        const ativo = () => pref() !== 'off';
        const pode = () => vivo && ativo() && !!o.tocando() && !(o.ocupado && o.ocupado());

        function dica() {
            if (dicaVista || !o.dica) return; dicaVista = true;
            const e = doc.createElement('div'); e.className = 'lei-dica'; e.id = 'lei-dica'; e.setAttribute('role', 'status'); e.textContent = o.dica; doc.body.appendChild(e);
            setTimeout(() => { if (e.parentNode) e.parentNode.removeChild(e); }, 3000);
        }
        function ligar() { t = null; if (ligado || !pode()) return; ligado = true; raiz.classList.add(classe); if (o.aoMudar) o.aoMudar(true); dica(); }
        function desligar() { if (!ligado) return; ligado = false; raiz.classList.remove(classe); if (o.aoMudar) o.aoMudar(false); }
        function armar(ms) { clearTimeout(t); t = null; if (pode()) t = setTimeout(ligar, ms || ESPERA); }
        function parar() { clearTimeout(t); t = null; desligar(); }
        const revelar = () => { if (ligado) desligar(); armar(VOLTA); };
        const aoMover = (e) => {
            const mexeu = Math.abs(e.clientX - ultX) + Math.abs(e.clientY - ultY) >= MOVE_MIN;
            ultX = e.clientX; ultY = e.clientY;
            if (mexeu && e.pointerType !== 'touch') revelar();
        };
        const aoApertar = (e) => { if (e.pointerType === 'mouse') revelar(); };
        // o toque que traz os controles de volta é engolido: não pula a narração para a frase tocada
        const aoClicar = (e) => { if (ligado) { e.preventDefault(); e.stopPropagation(); desligar(); armar(VOLTA); } else if (t) armar(VOLTA); };
        const aoTecla = () => { if (ligado || t || pode()) revelar(); };
        doc.addEventListener('pointermove', aoMover, true); doc.addEventListener('pointerdown', aoApertar, true);
        doc.addEventListener('click', aoClicar, true); doc.addEventListener('keydown', aoTecla, true);
        return {
            armar, parar, ligado: () => ligado, ativo,
            destruir() { vivo = false; parar(); ['pointermove', 'pointerdown', 'click', 'keydown'].forEach((n, i) => doc.removeEventListener(n, [aoMover, aoApertar, aoClicar, aoTecla][i], true)); }
        };
    }
    return { criar, ESPERA, VOLTA };
});
