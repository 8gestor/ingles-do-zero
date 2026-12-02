/*
 * notas.js — as NOTAS e COMENTÁRIOS do aluno sobre frases de um livro (R2.5h; proposta visual aprovada em 2026-11-23).
 * Ficam SÓ no aparelho: um item da store `kv` do banco novo (`dd-ingles-novo`) por livro, chave `notas:<idDoLivro>`. Não muda o desenho de
 * nenhum banco e nunca toca no `dd-ingles` do app de hoje. O texto do aluno não vai para a nuvem (regra do projeto); quem quiser levar
 * embora usa `exportarTexto()` (arquivo de texto).
 *
 *   criar({ kv, livro, agora }) -> notas
 *     kv     { get(chave) -> Promise<valor|undefined>, put(chave, valor) -> Promise }  (no app: o banco novo; nos testes: um mapa)
 *     livro  id do livro
 *   notas.carregar() · lista() · daFrase(p, s) · adicionar({ tipo, p, s, frase, texto }) · atualizar(id, texto) · remover(id)
 *   notas.marcas() -> Set de "p:s" (frases com algo guardado, para o ponto na margem) · notas.exportarTexto(titulo)
 * Tipos: 'nota' (anotação livre) e 'comentario' (resposta em inglês ao trecho). Itens: { id, tipo, p, s, frase, texto, criado }.
 *
 * Falha de gravação NÃO é engolida: a operação rejeita e a lista em memória volta ao que era (nada fica "guardado" só na tela).
 */
App.define('notas', [], function () {
    'use strict';
    const MAX = 4000, TIPOS = ['nota', 'comentario'];

    function criar(o) {
        const kv = o.kv, chave = 'notas:' + o.livro, agora = o.agora || Date.now;
        let itens = [], pronto = null, fila = Promise.resolve();
        const novoId = () => agora().toString(36) + Math.floor(Math.random() * 1679616).toString(36);

        function carregar() {
            return pronto || (pronto = Promise.resolve().then(() => kv.get(chave)).then((v) => { itens = Array.isArray(v) ? v.filter((x) => x && typeof x.texto === 'string' && x.id) : []; return lista(); }, () => { itens = []; return []; }));
        }
        const lista = () => itens.slice();
        const daFrase = (p, s) => itens.filter((x) => x.p === p && x.s === s);

        // muda uma cópia, grava, e só então adota; se a gravação falhar, a lista em memória fica como estava e o erro sobe
        async function mutar(fn) {
            await carregar();
            const antes = itens, nova = JSON.parse(JSON.stringify(itens));
            const r = fn(nova);
            if (r === false || r === null) return r;
            const gravacao = fila.then(() => kv.put(chave, nova));
            fila = gravacao.catch(() => {});
            await gravacao;
            itens = nova;
            return r;
        }

        function adicionar(d) {
            const texto = String((d && d.texto) || '').trim().slice(0, MAX);
            if (!texto || !d || TIPOS.indexOf(d.tipo) < 0) return Promise.resolve(null);
            return mutar((l) => { const item = { id: novoId(), tipo: d.tipo, p: Number(d.p) || 0, s: Number(d.s) || 0, frase: String(d.frase || '').slice(0, 600), texto, criado: agora() }; l.push(item); return item; });
        }
        function atualizar(id, texto) {
            const t = String(texto || '').trim().slice(0, MAX);
            if (!t) return Promise.resolve(false);
            return mutar((l) => { const it = l.find((x) => x.id === id); if (!it) return false; it.texto = t; return true; });
        }
        function remover(id) {
            return mutar((l) => { const i = l.findIndex((x) => x.id === id); if (i < 0) return false; l.splice(i, 1); return true; });
        }
        function marcas() { const m = new Set(); itens.forEach((x) => m.add(x.p + ':' + x.s)); return m; }
        function exportarTexto(titulo) {
            const rot = { nota: 'Nota', comentario: 'Comentário' };
            const ord = itens.slice().sort((a, b) => a.p - b.p || a.s - b.s || a.criado - b.criado);
            const linhas = ['Minhas notas — ' + (titulo || o.livro), ''];
            ord.forEach((x) => { linhas.push(rot[x.tipo] + ' · parágrafo ' + (x.p + 1) + ', frase ' + (x.s + 1), '“' + x.frase + '”', x.texto, ''); });
            return linhas.join('\n');
        }
        return { carregar, lista, daFrase, adicionar, atualizar, remover, marcas, exportarTexto };
    }
    return { criar };
});
