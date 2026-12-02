/*
 * regras.js — retorno da escrita POR REGRAS, na hora (R2.5h; decisão do autor em 2026-11-23: lista de regras, sem IA e sem internet).
 * Função pura: recebe o texto do aluno e devolve uma lista de pontos verdes (✓) e âmbar (○). Nada sai do aparelho.
 *
 *   avaliar(texto, { frase, palavras, meta }) -> { n, ingles, itens: [{ ok, txt }] }
 *     frase     a frase do livro que está sendo comentada (as palavras dela valem como "palavra do trecho")
 *     palavras  palavras extras do livro para usar (opcional)
 *     meta      número de palavras desejado (0 = sem meta)
 *
 * As regras são de propósito simples e honestas: dizem o que foi usado e sugerem o próximo passo; não corrigem nem dão nota.
 * Se o texto não parece inglês, avisa e não aplica as regras de inglês (o aluno pode anotar em português sem ser "reprovado").
 */
App.define('regras', [], function () {
    'use strict';
    const IRREGULARES = ('was were had did went came saw said gave took made knew thought found told felt became left brought began kept held wrote stood heard let meant set met ran paid sat spoke lay led read grew lost fell sent built understood drew broke spent cut rose drove bought wore chose flew stole ate got put believed wanted').split(' ');
    const CONECTORES = ['because', 'but', 'so', 'then', 'later', 'when', 'after', 'before', 'however', 'although', 'while', 'since', 'and', 'if', 'until'];
    const FUNCIONAIS = ['the', 'an', 'is', 'was', 'were', 'i', 'he', 'she', 'it', 'they', 'we', 'you', 'to', 'of', 'in', 'on', 'and', 'that', 'for', 'with', 'his', 'her', 'my', 'because', 'but', 'not', 'are', 'be', 'had', 'has', 'have', 'at'];
    const SEM_VALOR = FUNCIONAIS.concat(['this', 'there', 'their', 'what', 'which', 'from', 'would', 'could', 'should', 'about', 'into', 'than', 'then', 'them', 'been', 'will', 'your', 'very']);

    const palavrasDe = (t) => String(t || '').toLowerCase().match(/[\p{L}']+/gu) || [];
    const unicos = (a) => Array.from(new Set(a));
    const lista = (a, n) => unicos(a).slice(0, n || 3).join(', ');

    function avaliar(texto, o) {
        o = o || {};
        const ws = palavrasDe(texto), n = ws.length;
        const out = { n, ingles: true, itens: [] };
        if (!n) return out;
        const ehIngles = n < 5 || ws.filter((w) => FUNCIONAIS.indexOf(w) >= 0).length >= Math.max(1, Math.round(n * 0.12));
        if (!ehIngles) { out.ingles = false; out.itens.push({ ok: false, txt: 'Parece estar em português: escreva em inglês para receber o retorno.' }); return out; }

        const passado = ws.filter((w) => IRREGULARES.indexOf(w) >= 0 || (w.length > 4 && /ed$/.test(w) && !/^(need|feed|speed|seed|indeed|bleed|breed)$/.test(w)));
        out.itens.push(passado.length ? { ok: true, txt: 'Passado usado: ' + lista(passado) } : { ok: false, txt: 'Tente um verbo no passado, como said, was ou wanted.' });

        const con = ws.filter((w) => CONECTORES.indexOf(w) >= 0 && w !== 'and');
        out.itens.push(con.length ? { ok: true, txt: 'Conector usado: ' + lista(con) } : { ok: false, txt: 'Falta um conector: because, but, later.' });

        const base = palavrasDe(o.frase).filter((w) => w.length >= 4 && SEM_VALOR.indexOf(w) < 0).concat((o.palavras || []).map((w) => String(w).toLowerCase()));
        if (base.length) {
            const usadas = unicos(ws.filter((w) => base.indexOf(w) >= 0));
            out.itens.push(usadas.length ? { ok: true, txt: 'Palavra do trecho usada: ' + lista(usadas) } : { ok: false, txt: 'Use uma palavra do trecho: ' + lista(base, 3) + '.' });
        }

        if (o.meta > 0) out.itens.push(n >= o.meta ? { ok: true, txt: 'Meta de ' + o.meta + ' palavras atingida.' } : { ok: false, txt: 'Faltam ' + (o.meta - n) + (o.meta - n === 1 ? ' palavra' : ' palavras') + ' para a meta de ' + o.meta + '.' });
        return out;
    }
    return { avaliar, palavrasDe };
});
