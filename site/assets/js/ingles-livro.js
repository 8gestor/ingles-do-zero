/*
 * ingles-livro.js — página inicial enxuta e uma página por livro (pedido do autor, 24/12/2026). Primeiro livro: Noites Brancas.
 * Início: um cartão do livro; o plano semanal/estante e os textos do leitor ficam em seções fechadas (nada foi removido).
 * Página do livro: "antes de começar" e o plano em 5 sessões. Os textos foram preparados com apoio de IA e aguardam revisão do autor.
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D || !D.abrirRoteiro) return;
    const SLUG = 'dostoievski-noites-brancas';
    const pane = D.$('lb-pane-lib');
    if (!pane) return;
    const T = {
        pt: { autor: 'Fiódor Dostoiévski', livro: 'Noites Brancas', cont: 'Continuar de onde parei', comecar: 'Começar a ler', plano: 'Plano do livro', voltar: '← Biblioteca', outros: 'Outros livros e plano semanal', meus: 'Meus textos', antes: 'Antes de começar',
              texto: ['Dostoiévski (1821–1881) publicou "Noites Brancas" em 1848.', 'A história se passa em São Petersburgo. Tão ao norte, perto do começo do verão, a noite não chega a ficar escura: são as "noites brancas".', 'Um jovem solitário, o "Sonhador", conta em primeira pessoa o encontro com uma moça junto a um canal. São quatro noites e uma manhã.'],
              ia: 'Texto preparado com apoio de IA, aguardando revisão do autor.', sess: 'Sessão', ler: 'Ler e ouvir', min: 'min de leitura', lida: 'lida', agora: 'você está aqui', pct: 'lido',
              nomes: ['Primeira Noite', 'Segunda Noite', 'A história dela', 'Terceira Noite', 'Quarta Noite e a Manhã'] },
        en: { autor: 'Fyodor Dostoevsky', livro: 'White Nights', cont: 'Continue where I stopped', comecar: 'Start reading', plano: 'Book plan', voltar: '← Library', outros: 'Other books and weekly plan', meus: 'My texts', antes: 'Before you start',
              texto: ['Dostoevsky (1821–1881) published "White Nights" in 1848.', 'The story takes place in St. Petersburg. So far north, around the start of summer, the night never gets fully dark: these are the "white nights".', 'A lonely young man, the "Dreamer", tells in the first person how he meets a girl by a canal. Four nights and a morning.'],
              ia: 'Text prepared with AI help, awaiting the author\'s review.', sess: 'Session', ler: 'Read and listen', min: 'min of reading', lida: 'read', agora: 'you are here', pct: 'read',
              nomes: ['First Night', 'Second Night', 'Her story', 'Third Night', 'Fourth Night and Morning'] }
    };
    const TITULOS = [/^First Night$/i, /^Second Night$/i, /^Nastenka.s History$/i, /^Third Night$/i, /^Fourth Night$/i];      // onde cada sessão começa
    const MIN = [29, 36, 25, 17, 29];                                                                                          // 150 palavras por minuto
    const t = () => T[D.state.readLang === 'en' ? 'en' : 'pt'];
    const el = (tag, cls, txt) => { const e = document.createElement(tag); if (cls) e.className = cls; if (txt != null) e.textContent = txt; return e; };
    const btn = (txt, cls, fn) => { const b = el('button', 'lb-btn ' + (cls || ''), txt); b.type = 'button'; b.addEventListener('click', fn); return b; };

    const css = document.createElement('style');
    css.textContent = '#lb-livro-card,.lb-livro-sessao{border:2px solid currentColor;padding:14px 16px;margin:0 0 14px}#lb-livro-card h2,#lb-livro h2{margin:0 0 4px}' +
        '.lb-livro-acoes{display:flex;flex-wrap:wrap;gap:8px;margin-top:10px}.lb-livro-acoes .lb-btn,#lb-livro-voltar{min-height:44px}' +
        '#lb-livro p,#lb-livro-card p{margin:4px 0;text-align:left}#lb-outros,#lb-meus{border-top:1.5px solid currentColor;padding:6px 0}' +
        '#lb-outros>summary,#lb-meus>summary,#lb-livro-antes>summary{cursor:pointer;min-height:44px;display:flex;align-items:center;font-weight:700}' +
        '#lb-pane-lib.em-livro>:not(#lb-livro){display:none!important}#lb-pane-lib:not(.em-livro)>#lb-livro{display:none}';
    document.head.appendChild(css);

    // as seções antigas passam para dentro de blocos fechados
    const bloco = (id, ids) => {
        const det = el('details'); det.id = id; det.appendChild(el('summary'));
        ids.map((x) => D.$(x)).filter(Boolean).forEach((n) => det.appendChild(n));
        return det;
    };
    const outros = bloco('lb-outros', ['lb-a-week', 'lb-week']), meus = bloco('lb-meus', ['lb-h-docs', 'lb-tools', 'lb-docs', 'lb-storage']);
    const card = el('section'); card.id = 'lb-livro-card';
    const pagina = el('section'); pagina.id = 'lb-livro';
    pane.prepend(card, outros, meus, pagina);

    async function doc() {
        const metas = await D.db.all('meta');
        const m = metas.find((x) => x.x && x.x.roteiro === SLUG);
        if (!m) return null;
        const d = await D.db.get('docs', m.id);
        return d ? { m, d } : null;
    }
    const inicios = (d) => TITULOS.map((re) => d.paras.findIndex((p) => re.test((p.s && p.s[0] || '').trim())));
    async function abrir(sessao) {
        await D.abrirRoteiro(SLUG);
        if (sessao == null || !D.doc) return;
        const i = inicios(D.doc)[sessao];
        const alvo = i >= 0 && D.paraEl(i);
        if (alvo) setTimeout(() => alvo.scrollIntoView({ block: 'start' }), 80);
    }

    let vez = 0, antesAberto = null;
    async function render() {
        const eu = ++vez;
        desenhar(null);                                   // aparece na hora; o progresso entra quando o banco responder
        const info = await doc().catch(() => null);
        if (eu === vez && info) desenhar(info);
    }
    function desenhar(info) {
        const x = t();
        outros.firstChild.textContent = x.outros; meus.firstChild.textContent = x.meus;
        const pos = info ? (info.m.pos || 0) : 0, total = info ? info.d.paras.length : 0;
        const pct = total ? Math.min(100, Math.round(pos / (total - 1) * 100)) : 0;

        card.textContent = '';
        const a = el('div', 'lb-livro-acoes');
        const c = btn(pos > 0 ? x.cont : x.comecar, 'lb-primary', () => abrir(null)); c.id = 'lb-livro-continuar';
        const p = btn(x.plano, '', () => { pane.classList.add('em-livro'); window.scrollTo(0, 0); }); p.id = 'lb-livro-plano';
        a.append(c, p);
        card.append(el('h2', null, x.livro), el('p', null, x.autor + (pos > 0 ? ' · ' + pct + '% ' + x.pct : '')), a);

        pagina.textContent = '';
        const v = btn(x.voltar, '', () => { pane.classList.remove('em-livro'); window.scrollTo(0, 0); }); v.id = 'lb-livro-voltar';
        const antes = el('details'); antes.id = 'lb-livro-antes'; antes.open = antesAberto == null ? pos === 0 : antesAberto; antes.addEventListener('toggle', () => { antesAberto = antes.open; });
        antes.appendChild(el('summary', null, x.antes));
        x.texto.forEach((s) => antes.appendChild(el('p', null, s)));
        antes.appendChild(el('p', 'lb-note', x.ia));
        pagina.append(v, el('h2', null, x.livro), el('p', null, x.autor), antes);
        const ini = info ? inicios(info.d) : [];
        x.nomes.forEach((nome, i) => {
            const s = el('div', 'lb-livro-sessao');
            const fim = i + 1 < ini.length ? ini[i + 1] : total;
            const estado = !info || pos === 0 || ini[i] < 0 ? '' : pos >= fim - 1 ? ' · ✓ ' + x.lida : pos >= ini[i] ? ' · ' + x.agora : '';
            const ac = el('div', 'lb-livro-acoes'); ac.appendChild(btn(x.ler, '', () => abrir(i)));
            s.append(el('strong', null, x.sess + ' ' + (i + 1) + ' · ' + nome), el('p', null, MIN[i] + ' ' + x.min + estado), ac);
            pagina.appendChild(s);
        });
    }
    D.on('close', () => setTimeout(render, 60)); D.on('lang', render); D.on('imported', render);
    render();
})();
