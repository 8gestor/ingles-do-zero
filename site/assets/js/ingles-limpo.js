/*
 * ingles-limpo.js — LEITURA LIMPA em TODOS os aparelhos (computador, celular, tablet, e-reader, TV).
 * Pedido do autor (2026-12-02): "no momento da leitura os painéis superiores e inferiores se recolhem e só retornam quando eu tocar a tela ou
 * mexer o mouse, independente da configuração de escuta e leitura". Vale para todas as formas de leitura, com ênfase no teleprompter.
 *
 * Como funciona:
 *  - Enquanto a NARRAÇÃO toca (em qualquer modo, em qualquer combinação de Ler/Ouvir), depois de 3,5 s sem o aluno mexer em nada, os painéis saem:
 *    a barra de estudo, o Voltar, o status e o aviso (ingles.css); no teleprompter, a barra de cima, o painel de baixo e a barra de progresso; na
 *    legenda, os botões; e, pela mensagem do teleprompter (`dd-lab-immersive`), o cabeçalho, o rodapé e o menu do site pai. O ponteiro do mouse
 *    some junto. O texto, a marcação e a narração ficam, sem pulo na tela (os painéis do teleprompter e da legenda só ficam transparentes).
 *  - VOLTAM quando o aluno MEXE O MOUSE, TOCA na tela ou aperta uma tecla; somem de novo 3,5 s depois do último gesto. Parada a narração, ficam
 *    sempre à vista (é preciso poder apertar ▶).
 *  - O primeiro TOQUE só traz os controles de volta e não pula a narração para a frase tocada (o clique é engolido); com o mouse, o movimento já
 *    trouxe os controles antes do clique, que segue normal. Arrastar o dedo para rolar o texto não traz os controles.
 *  - Movimento de mouse só vale se a posição mudou de fato: o navegador dispara "mover" de mentira quando o layout muda sob o ponteiro parado,
 *    e isso faria os painéis piscarem.
 *  - Preferência `dd-ingles-limpo` no aparelho (botão em Configurações): 'auto' (padrão, ligada em todo aparelho) ou 'off' (desligada).
 *    O valor antigo 'on' vale como 'auto'.
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D || !D.on) return;
    const PREF = 'dd-ingles-limpo', ESPERA = 3500, VOLTA = 3500, MOVE_MIN = 4;
    let limpo = false, t = null, dicaVista = false, ultX = -1, ultY = -1;

    const preferencia = () => { try { return localStorage.getItem(PREF) === 'off' ? 'off' : 'auto'; } catch (e) { return 'auto'; } };
    const ativo = () => preferencia() !== 'off';
    const leitura = () => { const r = document.getElementById('lb-reader'); return !!(D.doc && r && !r.hidden); };
    const podeLimpar = () => ativo() && D.tts && D.tts.playing && leitura();

    function dica() {
        if (dicaVista) return; dicaVista = true;
        const e = document.createElement('div'); e.className = 'lb-limpo-dica'; e.id = 'lb-limpo-dica'; e.setAttribute('role', 'status');
        e.textContent = D.tx('limpoDica') || ''; document.body.appendChild(e);
        setTimeout(() => { if (e.parentNode) e.parentNode.removeChild(e); }, 3000);
    }
    const segurar = (mudar) => (D.segurarTela ? D.segurarTela(mudar) : mudar());      // o texto não pula quando os painéis saem e voltam
    function ligar() {
        t = null;
        if (limpo || !podeLimpar()) return;
        limpo = true;
        segurar(() => {
            document.body.classList.add('lb-limpo');
            if (D.state.mode !== 'tele') D.postParent({ type: 'dd-lab-immersive', on: true });      // no teleprompter o site pai já está limpo (ele cuida disso)
        });
        dica();
    }
    function desligar() {
        if (!limpo) return;
        limpo = false;
        segurar(() => {
            document.body.classList.remove('lb-limpo');
            if (D.state.mode !== 'tele') D.postParent({ type: 'dd-lab-immersive', on: false });
        });
    }
    function armar(ms) { clearTimeout(t); t = null; if (podeLimpar()) t = setTimeout(ligar, ms || ESPERA); }
    function parar() { clearTimeout(t); t = null; desligar(); }
    // um gesto do aluno: traz os controles de volta (se estavam recolhidos) e recomeça a contagem para sumirem
    function revelar() { if (limpo) desligar(); armar(VOLTA); }

    D.on('playstate', (e) => { if (e && e.playing) armar(); else parar(); });
    D.on('close', parar);
    D.on('mode', () => { parar(); armar(); });
    D.on('open', () => armar());
    // mouse: só movimento de verdade (posição mudou), nunca o "mover" de mentira do navegador
    document.addEventListener('pointermove', (e) => {
        const mexeu = Math.abs(e.clientX - ultX) + Math.abs(e.clientY - ultY) >= MOVE_MIN;
        ultX = e.clientX; ultY = e.clientY;
        if (mexeu && e.pointerType !== 'touch') revelar();
    }, true);
    // mouse apertado sem ter mexido: também revela (o clique segue); toque NÃO revela aqui: o clique dele é engolido logo abaixo
    document.addEventListener('pointerdown', (e) => { if (e.pointerType === 'mouse') revelar(); }, true);
    // o toque que traz os controles de volta é engolido: não pula a narração para a frase tocada
    document.addEventListener('click', (e) => {
        if (limpo) { e.preventDefault(); e.stopPropagation(); desligar(); armar(VOLTA); }
        else if (t) armar(VOLTA);                                            // tocar com os controles à vista adia o sumiço
    }, true);
    document.addEventListener('keydown', () => { if (limpo || t || podeLimpar()) revelar(); }, true);

    /* o botão da preferência, em Configurações: Ligada (padrão) · Desligada */
    const TXT = {
        pt: { h: 'Leitura limpa (todos os aparelhos)', ajuda: 'Para que serve: enquanto a narração toca, os painéis de cima e de baixo saem da tela e ficam só o texto, a marcação e a narração. Eles voltam quando você toca na tela, mexe o mouse ou aperta uma tecla, e somem de novo depois de alguns segundos. Em qualquer modo de leitura, com qualquer escolha de Ler e Ouvir.', auto: 'Ligada', off: 'Desligada' },
        en: { h: 'Clean reading (all devices)', ajuda: 'What it is for: while the narration plays, the top and bottom panels leave the screen and only the text, the highlighting and the narration remain. They come back when you tap the screen, move the mouse or press a key, and go away again after a few seconds. In any reading mode, with any choice of Read and Listen.', auto: 'On', off: 'Off' }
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
        ['auto', 'off'].forEach((v) => {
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

    D.limpo = { ligado: () => limpo, ativo, preferencia, ESPERA, VOLTA };
})();
