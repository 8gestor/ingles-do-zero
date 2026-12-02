/*
 * ingles-catalogo.js — TRADUÇÕES PRONTAS dos livros da Biblioteca (decisão do autor em 2026-12-02: opção A).
 * O Tradutor do Chrome só existe no computador; no celular, tablet, e-reader e TV o texto aparecia só no idioma original. Agora cada livro do
 * catálogo pode trazer a sua tradução num arquivo estático, `assets/livros/<chave>.pt.json`, que funciona em qualquer aparelho, sem internet
 * e sem enviar texto a ninguém. A tradução do Chrome do computador continua valendo para textos do próprio aluno.
 *
 * Formato do arquivo (v1): { v: 1, chave, de: 'en', para: 'pt', origem: 'texto da declaração', paras: [ [frase, frase…], … ] }
 *   `paras[i]` traduz o parágrafo i do livro, frase por frase: mesmo número de parágrafos e de frases do documento do aluno. Arquivo que não
 *   casa com o texto é IGNORADO (o livro abre normalmente, só sem a tradução pronta).
 * Chave: `x.roteiro` do documento (os 9 livros do roteiro).
 *
 * Fluxo do autor: no computador, abrir o livro, "Traduzir tudo" (Tradutor do Chrome) e tocar em "Exportar tradução para o catálogo": baixa o arquivo
 * `<chave>.pt.json`, que vai para `site/assets/livros/`. A origem é declarada na tela ("automática, ainda em revisão pelo autor") até a revisão.
 *
 * Regras: nos livros do catálogo a tradução pronta SUBSTITUI a tradução automática que já estivesse guardada (ela é só cache de máquina; o aluno não edita traduções); texto montado com `textContent`; sem recurso opcional (sem Blob/URL, mostra o texto para copiar).
 */
(function () {
    'use strict';
    const D = window.DDLab;
    if (!D || !D.on) return;
    const ORIGEM = 'Tradução automática do Chrome (computador), ainda não revisada pelo autor';
    const TXT = {
        pt: { nota: 'Tradução pronta do catálogo (automática, ainda em revisão pelo autor).', exportar: 'Exportar tradução para o catálogo', copiar: 'Este aparelho não baixa arquivos. Copie o texto abaixo e salve como ', feito: 'Arquivo gerado: ' },
        en: { nota: 'Ready-made catalog translation (automatic, still being reviewed by the author).', exportar: 'Export translation to the catalog', copiar: 'This device cannot download files. Copy the text below and save it as ', feito: 'File created: ' }
    };
    const tx = (k) => (TXT[D.state.readLang] || TXT.pt)[k];

    const chave = (doc) => { const x = (doc && doc.x) || {}; return x.roteiro ? String(x.roteiro) : null; };
    const baixar = (url) => new Promise((ok) => {
        try {
            const r = new XMLHttpRequest(); r.open('GET', url);
            r.onload = () => { if ((r.status === 0 || (r.status >= 200 && r.status < 300)) && r.responseText) { try { ok(JSON.parse(r.responseText)); } catch (e) { ok(null); } } else ok(null); };
            r.onerror = () => ok(null); r.send();
        } catch (e) { ok(null); }
    });
    // o arquivo só vale se casa com o texto: mesmo número de parágrafos e de frases em cada parágrafo
    function alinhado(arq, doc) {
        return !!(arq && arq.v === 1 && Array.isArray(arq.paras) && doc && arq.paras.length === doc.paras.length &&
            arq.paras.every((a, i) => Array.isArray(a) && a.length === doc.paras[i].s.length && a.every((s) => typeof s === 'string')));
    }
    const traduzido = (doc) => doc.paras.every((p, i) => Array.isArray(doc.tr[i]) && doc.tr[i].length === p.s.length);

    async function aplicar(doc) {
        const k = chave(doc);
        if (!k || !doc || doc.lang !== 'en' || (doc.x && doc.x.trCat)) return false;
        const arq = await baixar('assets/livros/' + k + '.pt.json');
        if (!alinhado(arq, doc) || D.doc !== doc) return false;
        arq.paras.forEach((a, i) => { doc.tr[i] = a.slice(); D.db.put('tr', a.slice(), doc.id + ':' + i).catch(() => {}); });      // o catálogo vale mais que a tradução automática guardada: ela é só cache de máquina
        doc.x = Object.assign({}, doc.x, { trCat: String(arq.origem || ORIGEM) }); D.saveMeta();
        if (D.repaintAll) D.repaintAll();
        if (D.setStatus) D.setStatus();
        pintar();
        return true;
    }

    /* ---- a nota de origem e o botão de exportar, no leitor ---- */
    const nota = document.createElement('p'); nota.className = 'lb-help'; nota.id = 'lb-cat-nota'; nota.hidden = true; nota.setAttribute('role', 'status');
    const botao = document.createElement('button'); botao.type = 'button'; botao.className = 'lb-btn'; botao.id = 'lb-export-tr'; botao.hidden = true;
    const area = document.createElement('textarea'); area.className = 'lb-input'; area.id = 'lb-export-text'; area.hidden = true; area.readOnly = true; area.rows = 6;
    (function montar() {
        const st = document.getElementById('lb-status'), estudo = document.getElementById('lb-study');
        if (st && st.parentNode) st.parentNode.insertBefore(nota, st.nextSibling);
        if (estudo) estudo.appendChild(botao);
        if (estudo && estudo.parentNode) estudo.parentNode.insertBefore(area, estudo.nextSibling);
    })();
    let avisoAte = 0;                                                       // a mensagem do download fica 10 s; a atualização periódica não a apaga
    function pintar() {
        const doc = D.doc, k = chave(doc);
        if (Date.now() >= avisoAte) { nota.hidden = !(doc && doc.x && doc.x.trCat); nota.textContent = nota.hidden ? '' : tx('nota'); }
        botao.textContent = tx('exportar');
        botao.hidden = !(doc && k && doc.lang === 'en' && !(doc.x && doc.x.trCat) && traduzido(doc));
        if (botao.hidden) area.hidden = true;
    }
    botao.addEventListener('click', () => {
        const doc = D.doc, k = chave(doc); if (!doc || !k || !traduzido(doc)) return;
        const json = JSON.stringify({ v: 1, chave: k, de: 'en', para: 'pt', origem: ORIGEM, paras: doc.paras.map((p, i) => doc.tr[i].slice()) });
        const nome = k + '.pt.json';
        try {
            if (!window.Blob || !window.URL || !URL.createObjectURL) throw new Error('sem download');
            const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([json], { type: 'application/json' })); a.download = nome;
            document.body.appendChild(a); a.click(); a.remove();
            nota.hidden = false; nota.textContent = tx('feito') + nome; avisoAte = Date.now() + 10000;
        } catch (e) {
            area.value = json; area.hidden = false; nota.hidden = false; nota.textContent = tx('copiar') + nome; avisoAte = Date.now() + 10000;
        }
    });
    D.on('open', (doc) => { pintar(); aplicar(doc || D.doc); });
    D.on('lang', pintar);
    D.on('close', () => { nota.hidden = true; botao.hidden = true; area.hidden = true; });
    setInterval(() => { if (D.doc && !(D.doc.x && D.doc.x.trCat) && !document.hidden) pintar(); }, 2000);     // o botão aparece quando "Traduzir tudo" termina

    D.catalogo = { chave, alinhado, aplicar, ORIGEM };
})();
