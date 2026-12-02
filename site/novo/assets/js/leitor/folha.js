/*
 * folha.js — a FOLHA "Comentar o trecho" do Leitor (R2.5h; proposta visual aprovada em 2026-11-23, opção A).
 * No celular sobe de baixo e cobre metade da tela; a partir de 900 px de largura vira uma coluna ao lado do texto (o CSS decide, o código
 * é o mesmo). Três abas sobre a frase escolhida:
 *   Nota       anotação livre do aluno (guardada só no aparelho)
 *   Comentar   resposta em inglês ao trecho, com retorno POR REGRAS enquanto digita (regras.js; sem IA, sem internet)
 *   Contexto   nota de contexto da curadoria, quando existir; senão diz com franqueza que ainda não há
 *
 * Regras de plataforma: alvos de 44 px; tudo funciona com toque, teclado ou mouse (Esc fecha, setas trocam de aba, Tab percorre); nada
 * depende de cor (✓ e ○ são texto; a aba ativa é negrito com traço); texto montado com `textContent`; foco volta a quem abriu.
 *
 *   criar({ host, notas, regras, contexto, pergunta, aoMudar }) -> folha
 *     host      elemento que recebe a folha
 *     notas     módulo de notas (notas.js) já criado para o livro
 *     regras    módulo de regras (regras.js)
 *     contexto  ({p, s, frase}) -> { texto, fonte } | null (pode ser promessa); opcional
 *     pergunta  ({p, s, frase}) -> texto da pergunta; opcional (sem ela, pede um comentário livre)
 *     aoMudar   (p) chamado quando algo foi guardado ou apagado naquele parágrafo (para o ponto na margem)
 *   folha.abrir({ p, s, frase, aba, el, de }) · folha.fechar() · folha.aberta() · folha.aba() · folha.raiz
 */
App.define('folha', [], function () {
    'use strict';
    const ABAS = [['nota', 'Nota'], ['comentar', 'Comentar'], ['contexto', 'Contexto']];
    const h = (tag, cls, txt) => { const e = document.createElement(tag); if (cls) e.className = cls; if (txt != null) e.textContent = txt; return e; };
    const largo = () => (window.matchMedia ? window.matchMedia('(min-width: 900px)').matches : window.innerWidth >= 900);

    function criar(o) {
        const notas = o.notas, regras = o.regras, aoMudar = o.aoMudar || (() => {});
        let trecho = null, abaAtual = 'nota', quemAbriu = null, ocupado = false;
        const raiz = h('aside', 'lei-folha'); raiz.hidden = true; raiz.setAttribute('role', 'region'); raiz.setAttribute('aria-label', 'Comentar o trecho'); raiz.id = 'lei-folha';
        const alca = h('div', 'lei-alca'); alca.setAttribute('aria-hidden', 'true');
        const cab = h('div', 'lei-folha-cab');
        const cita = h('blockquote', 'lei-cita'); cita.id = 'lei-cita';
        const fechaBtn = h('button', 'lei-btn lei-fecha', '✕ Fechar'); fechaBtn.type = 'button'; fechaBtn.setAttribute('aria-label', 'Fechar a folha'); fechaBtn.id = 'lei-fecha';
        cab.append(cita, fechaBtn);
        const abasEl = h('div', 'lei-abas'); abasEl.setAttribute('role', 'tablist'); abasEl.setAttribute('aria-label', 'Tipo de anotação');
        const abaBtn = {}, painel = {};
        ABAS.forEach(([id, rot]) => {
            const b = h('button', 'lei-aba', rot); b.type = 'button'; b.id = 'lei-aba-' + id; b.setAttribute('role', 'tab'); b.setAttribute('aria-controls', 'lei-pan-' + id); b.dataset.aba = id;
            abaBtn[id] = b; abasEl.append(b);
            const p = h('div', 'lei-painel'); p.id = 'lei-pan-' + id; p.setAttribute('role', 'tabpanel'); p.setAttribute('aria-labelledby', b.id); painel[id] = p;
        });
        const estado = h('p', 'lei-folha-estado'); estado.id = 'lei-folha-estado'; estado.setAttribute('role', 'status'); estado.setAttribute('aria-live', 'polite');

        /* ---- painéis ---- */
        const campos = {};
        function montarEscrita(tipo, titulo, ajuda, comRetorno) {
            const p = painel[tipo];
            const rot = h('label', 'lei-pergunta', titulo); const ta = h('textarea', 'lei-caixa'); ta.id = 'lei-txt-' + tipo; ta.rows = 4; ta.maxLength = 4000;
            rot.htmlFor = ta.id; ta.setAttribute('autocapitalize', 'sentences'); ta.setAttribute('spellcheck', tipo === 'comentar' ? 'true' : 'false'); if (tipo === 'comentar') ta.lang = 'en';
            const dica = h('p', 'lei-dica', ajuda);
            const ret = h('ul', 'lei-retorno'); ret.id = 'lei-ret-' + tipo; ret.setAttribute('aria-live', 'polite');
            const cont = h('p', 'lei-contagem'); cont.id = 'lei-cont-' + tipo;
            const guardar = h('button', 'lei-btn lei-forte', 'Guardar na margem'); guardar.type = 'button'; guardar.id = 'lei-guardar-' + tipo;
            const linha = h('div', 'lei-botoes'); linha.append(guardar);
            const lista = h('div', 'lei-itens'); lista.id = 'lei-itens-' + tipo;
            p.append(rot, ta); if (comRetorno) p.append(ret, cont); p.append(dica, linha, lista);
            campos[tipo] = { ta, ret, cont, lista, guardar, rot };
            ta.addEventListener('input', () => retorno(tipo));
            guardar.addEventListener('click', () => guardarItem(tipo));
        }
        montarEscrita('nota', 'Sua nota (fica só neste aparelho)', 'Escreva em português ou em inglês. Não sai do aparelho e não conta como estudo de escrita.', false);
        montarEscrita('comentar', 'Comente o trecho, em inglês', 'Escreva com as suas palavras. O retorno aparece enquanto você digita, sem internet.', true);
        const ctx = painel.contexto; const ctxTexto = h('p', 'lei-ctx'); ctxTexto.id = 'lei-ctx-texto'; const ctxFonte = h('p', 'lei-ctx-fonte'); ctxFonte.id = 'lei-ctx-fonte'; ctx.append(ctxTexto, ctxFonte);
        raiz.append(alca, cab, abasEl, painel.nota, painel.comentar, painel.contexto, estado);
        o.host.append(raiz);

        /* ---- comportamento ---- */
        function retorno(tipo) {
            const c = campos[tipo]; if (tipo !== 'comentar') return;
            const r = regras.avaliar(c.ta.value, { frase: trecho && trecho.frase, meta: 0 });
            c.ret.textContent = '';
            r.itens.forEach((it) => c.ret.append(h('li', it.ok ? 'ok' : 'falta', (it.ok ? '✓ ' : '○ ') + it.txt)));
            c.cont.textContent = r.n ? r.n + (r.n === 1 ? ' palavra' : ' palavras') : '';
        }
        function dizer(t, erro) { estado.textContent = t; estado.className = 'lei-folha-estado' + (erro ? ' erro' : ''); }
        function listar(tipo) {
            const c = campos[tipo], l = c.lista; l.textContent = '';
            const itens = trecho ? notas.daFrase(trecho.p, trecho.s).filter((x) => x.tipo === (tipo === 'nota' ? 'nota' : 'comentario')) : [];
            if (!itens.length) return;
            l.append(h('p', 'lei-subtitulo', tipo === 'nota' ? 'Já guardado nesta frase' : 'Seus comentários nesta frase'));
            itens.forEach((it) => {
                const li = h('div', 'lei-item'); li.dataset.id = it.id;
                const t = h('p', 'lei-item-texto', it.texto);
                const ap = h('button', 'lei-btn lei-apagar', 'Apagar'); ap.type = 'button'; ap.setAttribute('aria-label', 'Apagar: ' + it.texto.slice(0, 40));
                let aguarda = false, tm = 0;
                ap.addEventListener('click', async () => {
                    if (!aguarda) { aguarda = true; ap.textContent = 'Toque de novo para apagar'; tm = setTimeout(() => { aguarda = false; ap.textContent = 'Apagar'; }, 4000); return; }
                    clearTimeout(tm);
                    const p0 = it.p;
                    try { await notas.remover(it.id); dizer('Apagado.'); } catch (e) { dizer('Não foi possível apagar neste aparelho.', true); return; }
                    if (trecho) listar(tipo);
                    aoMudar(p0);
                });
                li.append(t, ap); l.append(li);
            });
        }
        async function guardarItem(tipo) {
            if (!trecho || ocupado) return;
            const c = campos[tipo], texto = c.ta.value.trim();
            if (!texto) { dizer('Escreva algo antes de guardar.', true); c.ta.focus(); return; }
            ocupado = true; c.guardar.disabled = true;
            const alvo = { p: trecho.p, s: trecho.s, frase: trecho.frase };
            try {
                await notas.adicionar({ tipo: tipo === 'nota' ? 'nota' : 'comentario', p: alvo.p, s: alvo.s, frase: alvo.frase, texto });
                if (trecho) { c.ta.value = ''; retorno(tipo); dizer('Guardado na margem desta frase.'); listar(tipo); }
                aoMudar(alvo.p);
            } catch (e) { dizer('Não foi possível guardar neste aparelho (sem espaço ou armazenamento bloqueado). O texto continua aqui para você copiar.', true); }
            finally { ocupado = false; c.guardar.disabled = false; }
        }
        function mostrarAba(id, foco) {
            if (!abaBtn[id]) id = 'nota'; abaAtual = id;
            ABAS.forEach(([k]) => { const on = k === id; abaBtn[k].setAttribute('aria-selected', String(on)); abaBtn[k].tabIndex = on ? 0 : -1; painel[k].hidden = !on; });
            if (id === 'contexto') carregarContexto(); else if (id === 'comentar') retorno('comentar');
            if (foco) { if (id === 'contexto') abaBtn[id].focus(); else campos[id].ta.focus(); }
        }
        async function carregarContexto() {
            ctxTexto.textContent = ''; ctxFonte.textContent = '';
            if (!trecho) return;
            let r = null;
            try { r = o.contexto ? await o.contexto({ p: trecho.p, s: trecho.s, frase: trecho.frase }) : null; } catch (e) { r = null; }
            if (!trecho) return;
            if (r && r.texto) { ctxTexto.textContent = r.texto; ctxFonte.textContent = r.fonte ? 'Fonte: ' + r.fonte : 'Texto da curadoria, revisado pelo autor.'; }
            else ctxTexto.textContent = 'Ainda não há nota de contexto para este trecho. Use a aba Nota para registrar o que você descobrir.';
        }
        function perguntaDe() { try { return (o.pergunta && o.pergunta({ p: trecho.p, s: trecho.s, frase: trecho.frase })) || ''; } catch (e) { return ''; } }
        function teclas(e) { if (e.key === 'Escape' && !raiz.hidden) { e.preventDefault(); fechar(); } }
        abasEl.addEventListener('keydown', (e) => {
            if (e.key !== 'ArrowRight' && e.key !== 'ArrowLeft' && e.key !== 'Home' && e.key !== 'End') return;
            e.preventDefault(); const ids = ABAS.map((a) => a[0]), i = ids.indexOf(abaAtual);
            const j = e.key === 'Home' ? 0 : e.key === 'End' ? ids.length - 1 : (i + (e.key === 'ArrowRight' ? 1 : -1) + ids.length) % ids.length;
            mostrarAba(ids[j]); abaBtn[ids[j]].focus();
        });
        ABAS.forEach(([id]) => abaBtn[id].addEventListener('click', () => mostrarAba(id)));
        fechaBtn.addEventListener('click', () => fechar());

        function abrir(d) {
            trecho = { p: d.p, s: d.s, frase: String(d.frase || '') };
            quemAbriu = d.de || null;
            cita.textContent = trecho.frase;
            campos.nota.ta.value = ''; campos.comentar.ta.value = ''; dizer('');
            const pg = perguntaDe(); campos.comentar.rot.textContent = pg || 'Comente o trecho, em inglês';
            raiz.hidden = false; document.addEventListener('keydown', teclas);
            listar('nota'); listar('comentar'); mostrarAba(d.aba || 'nota', true);
            if (d.el && !largo() && d.el.getBoundingClientRect) {                       // no celular a folha cobre a parte de baixo: sobe a frase para a parte de cima
                const r = d.el.getBoundingClientRect();
                if (r.bottom > window.innerHeight * 0.4) window.scrollBy(0, r.top - Math.max(90, window.innerHeight * 0.12));
            }
        }
        function fechar() {
            if (raiz.hidden) return;
            raiz.hidden = true; document.removeEventListener('keydown', teclas); trecho = null;
            const volta = quemAbriu; quemAbriu = null; try { if (volta && volta.focus) volta.focus(); } catch (e) { /* sem foco */ }
        }
        return { abrir, fechar, aberta: () => !raiz.hidden, aba: () => abaAtual, trecho: () => trecho && { p: trecho.p, s: trecho.s }, raiz, destruir() { fechar(); raiz.remove(); } };
    }
    return { criar };
});
