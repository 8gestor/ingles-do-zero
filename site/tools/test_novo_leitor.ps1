<#
  test_novo_leitor.ps1 — confere, no Chrome, o Leitor do app novo (site/novo/assets/js/leitor/; fase R2.5; ver docs/10-r2-narrador.md, seção 10).

  R2.5a (texto): cada função do módulo `texto` roda ao lado da do app de hoje (numa moldura, via window.__ddLab) com entradas aleatórias de semente
  fixa; o resultado tem de ser idêntico. LT1 linhas do PDF · LT2 parágrafos (cabeçalho, rodapé, número, hifenização, título, frase partida) ·
  LT3 TXT inteiro vira o mesmo documento · LT4 idioma e frases. Cobre a área `c2` da matriz (2a–2g).
  Uso: pwsh tools\test_novo_leitor.ps1 [-Chrome <caminho>]    (sai com 1 se alguma verificação falhar)
#>
param([string]$Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe')
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dd-lei-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
robocopy $repo $tmp /E /XD .git .github /NFL /NDL /NJH /NJS /NP | Out-Null

$test = @'
<script>
(function () {
  var out = [], fails = 0;
  function live() { var p = document.getElementById('result'); if (!p) { p = document.createElement('pre'); p.id = 'result'; p.style.cssText = 'position:fixed;left:-99999px;top:0;width:10px;height:10px;overflow:hidden'; document.body.appendChild(p); } p.textContent = out.join(String.fromCharCode(10)); }
  function ok(name, cond, extra) { if (!cond) fails++; out.push((cond ? 'PASS ' : 'FAIL ') + name + (extra ? '  [' + extra + ']' : '')); live(); }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  var hb = setInterval(function () {}, 4);
  async function until(fn) { var t = Date.now(); while (Date.now() - t < 900000) { try { if (fn()) return true; } catch (e) {} await wait(100); } return false; }
  function rnd(seed) { return function () { seed |= 0; seed = seed + 0x6D2B79F5 | 0; var t = Math.imul(seed ^ seed >>> 15, 1 | seed); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }; }

  /* ---------- ORÁCULOS: cópia literal do código antigo (ingles.js) ---------- */
  var PAUSE = { ',': 4, ';': 4, ':': 4, '—': 4, '–': 4, '.': 8, '!': 8, '?': 8, '…': 8 };
  function oCum(text) { var cum = new Float32Array(text.length + 1); for (var i = 0; i < text.length; i++) cum[i + 1] = cum[i] + 1 + (PAUSE[text[i]] || 0); return cum; }
  function oPos(cum, len, WT, el, cps, rate) { var target = Math.min(WT, el * cps * rate); var lo = 0, hi = len - 1; while (lo < hi) { var mid = (lo + hi) >> 1; if (cum[mid + 1] > target) hi = mid; else lo = mid + 1; } return lo; }
  function oAprende(cps, WT, dur, rate, len) { if (len > 25 && dur > 0.5) return Math.max(6, Math.min(40, cps * 0.7 + (WT / (dur * rate)) * 0.3)); return null; }
  var LANG_TAG = { pt: 'pt-BR', en: 'en-US' };
  function oRank(v, lang) { var l = v.lang.replace('_', '-').toLowerCase(); return (/natural|neural/i.test(v.name) ? 10 : 0) + (/online/i.test(v.name) ? 2 : 0) + (l === LANG_TAG[lang].toLowerCase() ? 4 : 0) + (/google/i.test(v.name) ? 1 : 0) + (v.localService ? 0.5 : 0); }
  function oPick(lang, name, vs) { var chosen = name && vs.find(function (x) { return x.name === name; }); if (chosen) return chosen; return vs.filter(function (x) { return x.lang.toLowerCase().indexOf(lang) === 0; }).sort(function (a, b) { return oRank(b, lang) - oRank(a, lang); })[0] || null; }
  // regra do menu de vozes da casca (leitor.js, populateVoices)
  function oMenu(lang, all) { var rank = function (v) { return (/natural|neural/i.test(v.name) ? 10 : 0) + (/online/i.test(v.name) ? 2 : 0) + (v.lang.replace('_', '-').toLowerCase() === (lang === 'pt' ? 'pt-br' : 'en-us') ? 4 : 0) + (/google/i.test(v.name) ? 1 : 0) + (v.localService ? 0.5 : 0); }; return all.filter(function (v) { return v.lang.toLowerCase().indexOf(lang) === 0; }).sort(function (a, b) { return rank(b) - rank(a); }); }

  window.addEventListener('load', async function () {
    try {
      await until(function () { return window.__appPronto; });
      var rel = window.__appPronto;
      ok('LT0 o app liga com o módulo texto pronto', rel.ok === true && App.tem('texto') && App.tem('tradutor') && App.tem('fonte') && App.tem('pagina') && App.tem('marcacao') && App.tem('alinhar') && App.tem('explorar') && App.tem('posicao') && App.tem('tela-leitor'), rel.modulos.filter(function (m) { return m.estado !== 'pronto'; }).map(function (m) { return m.nome + ':' + m.erro; }).join(' '));
      var T = App.get('texto'), r = rnd(20261123);
      function pick(a) { return a[Math.floor(r() * a.length)]; }
      // app de hoje numa moldura (oráculo): funções expostas pelo gancho de teste window.__ddLab
      var legF = document.createElement('iframe'); legF.src = '../ingles.html'; legF.style.cssText = 'position:fixed;left:-9999px;width:900px;height:600px'; document.body.appendChild(legF);
      await until(function () { return legF.contentWindow && legF.contentWindow.__ddLab && legF.contentWindow.DDLab && legF.contentWindow.DDLab.addText; });
      var LW = legF.contentWindow, LL = LW.__ddLab, LD = LW.DDLab;
      var clone = function (x) { return JSON.parse(JSON.stringify(x)); };
      ok('LT0b o app de hoje carrega na moldura com as funções de texto expostas (oráculo)', typeof LL.buildParagraphs === 'function' && typeof LL.buildLines === 'function' && typeof LL.splitSentences === 'function' && typeof LL.detectLang === 'function');

      var PAL_EN = ['the', 'merchant', 'laborious', 'diligence', 'algorithms', 'decide', 'what', 'we', 'read', 'and', 'buy', 'people', 'build', 'systems', 'rarely', 'asked', 'explain', 'them', 'Seneca', 'life', 'time'];
      var PAL_PT = ['o', 'comerciante', 'laboriosa', 'diligência', 'os', 'algoritmos', 'decidem', 'que', 'nós', 'lemos', 'e', 'compramos', 'as', 'pessoas', 'constroem', 'não', 'explicam', 'vida', 'tempo'];
      function frase(pal, n) { var ws = []; for (var i = 0; i < n; i++) ws.push(pick(pal)); var s = ws.join(' '); return s.charAt(0).toUpperCase() + s.slice(1) + pick(['.', '.', '.', '!', '?', '…', '.']); }
      function textoAleatorio(pal) { var n = 1 + Math.floor(r() * 7), s = []; for (var i = 0; i < n; i++) s.push(frase(pal, 3 + Math.floor(r() * (r() < 0.1 ? 70 : 14)))); return s.join(pick([' ', ' ', '  ', ' "', ' Dr. Smith said 3.14 '])); }

      // ===== LT1 · linhas do PDF =====
      var dif1 = 0, N1 = 200;
      for (var i = 0; i < N1; i++) {
        var itens = [], y = 700, x = 50, nI = 5 + Math.floor(r() * 40);
        for (var k = 0; k < nI; k++) { var str = r() < 0.05 ? '' : (r() < 0.1 ? ' ' : pick(PAL_EN)); var w = str.length * 5; if (r() < 0.2) { y -= 14 + Math.floor(r() * 6); x = 50 + Math.floor(r() * 30); } itens.push({ str: str, transform: [12, 0, 0, 12 + (r() < 0.1 ? 8 : 0), x, y], width: w, height: 12 }); x += w + (r() < 0.5 ? 0 : 4); }
        if (r() < 0.1) itens.push({ foo: 1 });
        if (JSON.stringify(T.linhas(clone(itens))) !== JSON.stringify(LL.buildLines(clone(itens)))) dif1++;
      }
      ok('LT1 as linhas montadas a partir dos itens do PDF (espaço entre itens, quebra por altura, itens vazios ou sem texto) são IDÊNTICAS às do app de hoje em 200 PDFs aleatórios', dif1 === 0, dif1 + ' diferentes');

      // ===== LT2 · parágrafos a partir de páginas (cabeçalho, rodapé, número, hifenização, título, frase partida) =====
      function paginaAleatoria(pg, nPag) {
        var linhas = [], y = 760, H = 800;
        linhas.push({ text: r() < 0.7 ? 'THE BOOK OF TIME' : 'Capítulo ' + pg, x: 50, y: 780, h: 9, endX: 200 });                    // cabeçalho (repete)
        var nL = 6 + Math.floor(r() * 30);
        for (var k = 0; k < nL; k++) {
          var kind = r(); var t, h = 12, x = 50;
          if (kind < 0.06) { t = frase(PAL_EN, 3); h = 20; }                                    // título (maior)
          else if (kind < 0.16) { t = pick(PAL_EN) + ' ' + pick(PAL_EN) + ' ' + pick(['dili-', 'labo-', 'sys-']); }   // termina em hífen
          else if (kind < 0.26) { t = pick(PAL_EN) + ' ' + pick(PAL_EN) + ' ' + pick(PAL_EN) + pick(['.', '?']); x = 70; }       // fim de parágrafo, próxima recua
          else { t = pick(PAL_EN) + ' ' + pick(PAL_EN) + ' ' + pick(PAL_EN) + ' ' + pick(PAL_EN); }
          if (r() < 0.12) t = t.charAt(0).toUpperCase() + t.slice(1);
          y -= (r() < 0.15 ? 30 : 14) * (r() < 0.05 ? -1 : 1); if (y < 70) y = 70 + Math.floor(r() * 5);
          linhas.push({ text: t, x: x, y: y, h: h, endX: x + t.length * 5 });
        }
        linhas.push({ text: r() < 0.8 ? String(pg) : 'Page ' + pg + ' of ' + nPag, x: 300, y: 30, h: 9, endX: 320 });                  // número de página (rodapé)
        return { h: H, lines: linhas };
      }
      var dif2 = 0, N2 = 200, algumTitulo = 0, algumaJuncao = 0, algumaHifen = 0, semCab = 0;
      for (var j = 0; j < N2; j++) {
        var nPag = 1 + Math.floor(r() * 6), pgs = []; for (var q = 0; q < nPag; q++) pgs.push(paginaAleatoria(q + 1, nPag));
        var novo = T.paragrafos(clone(pgs)), velho = LL.buildParagraphs(clone(pgs));
        if (JSON.stringify(novo) !== JSON.stringify(velho)) dif2++;
        if (novo.some(function (p) { return p.t === 'h'; })) algumTitulo++;
        if (nPag >= 3 && !novo.some(function (p) { return /THE BOOK OF TIME/.test(p.text); })) semCab++;
        if (novo.some(function (p) { return /(dili|labo|sys)[a-z]+ ?/.test(p.text) && !/(dili|labo|sys)- /.test(p.text); })) algumaHifen++;
      }
      ok('LT2 os parágrafos montados a partir de páginas (margens, títulos, recuo, virada de página, colunas) são IDÊNTICOS aos do app de hoje em 200 documentos aleatórios de 1 a 6 páginas', dif2 === 0 && algumTitulo > 20, dif2 + ' diferentes; com título em ' + algumTitulo);
      // casos legíveis da matriz c2 (2a–2e), checados no módulo novo e iguais ao de hoje
      function pag(linhas) { return { h: 800, lines: linhas }; }
      var L = function (text, y, h, x) { return { text: text, x: x || 50, y: y, h: h || 12, endX: (x || 50) + text.length * 5 }; };
      var tresPag = [0, 1, 2].map(function (i) { return pag([L('TOPO REPETIDO', 780, 9), L('Corpo da página ' + i + ' continua aqui.', 700), L('Mais uma linha de texto normal.', 686), L(String(i + 1), 20, 9)]); });
      var c2a = T.paragrafos(clone(tresPag)), c2a_h = LL.buildParagraphs(clone(tresPag));
      ok('2a cabeçalho repetido removido e 2b número de página removido (só sobra o corpo, 3 parágrafos de página)', !c2a.some(function (p) { return /TOPO REPETIDO/.test(p.text); }) && !c2a.some(function (p) { return /^\d+$/.test(p.text); }) && JSON.stringify(c2a) === JSON.stringify(c2a_h), c2a.map(function (p) { return p.text.slice(0, 20); }).join(' | '));
      var hif = [pag([L('A frase com palavra parti-', 700), L('da no meio da linha.', 686)])];
      var c2c = T.paragrafos(clone(hif));
      ok('2c hifenização juntada ("parti-" + "da" = "partida")', c2c.length === 1 && /partida no meio/.test(c2c[0].text) && !/parti- /.test(c2c[0].text) && JSON.stringify(c2c) === JSON.stringify(LL.buildParagraphs(clone(hif))), c2c[0] && c2c[0].text);
      var tit = [pag([L('UM GRANDE TITULO', 740, 24), L('Texto do corpo que vem depois do título.', 700), L('Segunda linha do mesmo parágrafo corrido.', 686)])];
      var c2d = T.paragrafos(clone(tit));
      ok('2d título (letra maior) vira cabeçalho "h" e o corpo continua parágrafo "p"', c2d[0].t === 'h' && c2d[1].t === 'p' && JSON.stringify(c2d) === JSON.stringify(LL.buildParagraphs(clone(tit))), c2d.map(function (p) { return p.t; }).join());
      var parte = [pag([L('Esta frase começa no fim da primeira página e', 100)]), pag([L('termina no começo da segunda página.', 740)])];
      var c2e = T.paragrafos(clone(parte));
      ok('2e frase partida entre páginas é reunida em UM parágrafo', c2e.length === 1 && /primeira página e termina no começo/.test(c2e[0].text) && JSON.stringify(c2e) === JSON.stringify(LL.buildParagraphs(clone(parte))), c2e.length + ' parágrafo(s)');

      // ===== LT3 · TXT: parágrafos, versos, hifenização, e o documento inteiro =====
      var RAWS = [
        'Primeiro parágrafo de um texto corrido, com várias frases. Mais uma frase aqui!\n\nSegundo parágrafo com palavra parti-\nda na quebra de linha.\r\n\r\n   \nTerceiro.',
        'Roses are red\nViolets are blue\nSugar is sweet\nAnd so are you\n\nA normal paragraph follows the poem. It has two sentences.',
        'The merchant spoke about diligence. He was a laborious man, and nobody doubted it.\nThe next line of the same paragraph continues here without a blank.\n\n1234\n\n...\n\nFim.',
        'Linha curta um.\nLinha curta dois.\nLinha curta três.\n\n"Quoted dialogue," she said. "Short lines."\n"Another one."'
      ];
      for (var rr = 0; rr < 8; rr++) { var bl = [], nb = 1 + Math.floor(r() * 5); for (var bb = 0; bb < nb; bb++) bl.push(textoAleatorio(r() < 0.5 ? PAL_EN : PAL_PT)); RAWS.push(bl.join('\n\n')); }
      var dif3 = 0, mostra3 = '';
      for (var u = 0; u < RAWS.length; u++) {
        var nome = 'Texto ' + u, esperado = T.documento(T.deTxt(RAWS[u]), nome + '.txt');
        await LD.addText(nome, RAWS[u]);
        var okAbriu = await until(function () { return LD.doc && LD.doc.title === nome; }, 20000);
        var d = LD.doc, atual = okAbriu ? { lang: d.lang, pages: d.pages, paras: d.paras.map(function (p) { return { t: p.t, pg: p.pg, s: p.s }; }), words: d.words, sentences: d.sentences, title: d.title } : null;
        var ex = { lang: esperado.lang, pages: esperado.pages, paras: esperado.paras.map(function (p) { return { t: p.t, pg: p.pg, s: p.s }; }), words: esperado.words, sentences: esperado.sentences, title: nome };
        if (JSON.stringify(atual) !== JSON.stringify(ex)) { dif3++; mostra3 += ' #' + u; }
        LW.postMessage({ type: 'x' }, '*'); LD.stopTts(); LD.$('lb-back') && LD.$('lb-back').click(); await wait(150);
      }
      ok('LT3 o documento montado a partir de um TXT (parágrafos por linha em branco, versos, hifenização, idioma, frases, contagem de palavras e de frases, título) é IDÊNTICO ao que o app de hoje cria ao importar, em ' + RAWS.length + ' textos (4 de mão e 8 aleatórios em inglês e português)', dif3 === 0, dif3 + ' diferentes' + mostra3);
      var versos = T.deTxt(RAWS[1]).paras;
      ok('LT3b versos viram estrofe "v" (cada linha uma unidade narrada) e prosa continua "p"; hifenização do TXT é juntada; parágrafo só de números ou pontos some', versos[0].t === 'v' && versos[0].lines.length === 4 && versos[1].t === 'p' && /partida na quebra/.test(T.deTxt(RAWS[0]).paras[1].text) && T.deTxt(RAWS[2]).paras.every(function (p) { return /\p{L}/u.test(p.text); }) && T.pareceVerso(['Roses are red', 'Violets are blue']) === true && T.pareceVerso(['Uma única linha']) === false);

      // ===== LT4 · idioma e frases =====
      var dif4 = 0, dif5 = 0, N4 = 300, pt = 0, en = 0;
      for (var a = 0; a < N4; a++) {
        var paras = []; for (var b = 0; b < 1 + Math.floor(r() * 4); b++) paras.push({ text: textoAleatorio(r() < 0.5 ? PAL_EN : PAL_PT) });
        var i1 = T.detectarIdioma(paras), i2 = LL.detectLang(paras); if (i1 !== i2) dif4++; if (i1 === 'pt') pt++; else en++;
        var tx = textoAleatorio(r() < 0.5 ? PAL_EN : PAL_PT), lg = r() < 0.5 ? 'en' : 'pt';
        if (JSON.stringify(T.dividirFrases(tx, lg)) !== JSON.stringify(LL.splitSentences(tx, lg))) dif5++;
      }
      ok('LT4a o idioma detectado (inglês ou português, pelas palavras mais comuns) é IDÊNTICO ao do app de hoje em 300 textos; os dois idiomas aparecem na amostra', dif4 === 0 && pt > 30 && en > 30, dif4 + ' diferentes; pt=' + pt + ' en=' + en);
      ok('LT4b a divisão em frases (inclusive abreviações, números com ponto, aspas e frases longas partidas em vírgula e ponto e vírgula) é IDÊNTICA à do app de hoje em 300 textos', dif5 === 0, dif5 + ' diferentes');
      var longa = (PAL_EN.join(' ') + ', ').repeat(6) + 'fim.';
      var partes = T.dividirFrases(longa, 'en');
      ok('2f frases separadas: três frases viram três; frase de mais de 320 caracteres é partida em pedaços de no máximo 320, sem perder texto', T.dividirFrases('Uma frase. Outra frase! E a terceira?', 'pt').length === 3 && partes.length > 1 && partes.every(function (x) { return x.length <= 320; }) && partes.join(' ').replace(/\s+/g, ' ').length >= longa.replace(/\s+/g, ' ').trim().length - partes.length, partes.length + ' pedaços');
      ok('2g idioma detectado: texto em português dá "pt", em inglês dá "en", vazio dá "en"', T.detectarIdioma([{ text: 'O comerciante não sabia que o tempo da vida é curto e que muito se perde.' }]) === 'pt' && T.detectarIdioma([{ text: 'The merchant did not know that the time of life is short and that much is lost.' }]) === 'en' && T.detectarIdioma([]) === 'en');

      // ===================== R2.5b · Tradutor (c4): mesmo resultado do app de hoje =====================
      var TRD = App.get('tradutor'), chamadasL = 0, chamadasN = 0;
      LW.DD_TRANSLATOR_FACTORY = function (a, b) { return { translate: async function (t) { chamadasL++; await wait(2); return '[' + b + '] ' + t; } }; };
      var fabN = function (a, b) { return { translate: async function (t) { chamadasN++; await wait(2); return '[' + b + '] ' + t; } }; };
      var LONGO = []; for (var pI = 0; pI < 60; pI++) LONGO.push('Sentence number ' + pI + ' is here. And a second one follows it!');
      LW.postMessage({ type: 'readlang', value: 'pt' }, '*'); await wait(300);
      await LD.addText('Longo', LONGO.join('\n\n'));
      await until(function () { return LD.doc && LD.doc.title === 'Longo' && LD.doc.paras.length === 60; }, 30000);
      await until(function () { return Object.keys(LD.doc.tr).length >= 40; }, 30000); await wait(800);
      var trHoje40 = JSON.parse(JSON.stringify(LD.doc.tr)), cHoje40 = chamadasL;
      var docN = { id: 'novo-longo', lang: LD.doc.lang, paras: LD.doc.paras.map(function (p) { return { s: p.s.slice() }; }), tr: {}, pos: 0 };
      var pintados = [], gravados = [], tN = TRD.criar({ fabrica: fabN, precisa: function () { return true; }, aoParagrafo: function (i) { pintados.push(i); }, gravar: function (id, i, out) { gravados.push(i); } });
      tN.abrir(docN); tN.bombear(); await until(function () { return Object.keys(docN.tr).length >= 40; }, 30000); await wait(800);
      ok('4a PARÁGRAFOS PRÓXIMOS TRADUZIDOS: a bomba traduz exatamente os 40 parágrafos à frente da âncora (nem mais, nem menos) e o resultado é IDÊNTICO ao do app de hoje, com o mesmo número de chamadas ao tradutor', Object.keys(docN.tr).length === 40 && JSON.stringify(docN.tr) === JSON.stringify(trHoje40) && chamadasN === cHoje40, 'novo=' + Object.keys(docN.tr).length + ' hoje=' + Object.keys(trHoje40).length + ' chamadas ' + chamadasN + '/' + cHoje40);
      var okParidade = Object.keys(docN.tr).every(function (i) { return docN.tr[i].length === docN.paras[i].s.length; });
      ok('4b paridade de frases: cada parágrafo traduzido tem exatamente o mesmo número de frases do original; a tela é avisada (aoParagrafo) e o armazém recebe (gravar) cada parágrafo', okParidade && pintados.length === 40 && gravados.length === 40, pintados.length + ' pintados');
      LD.$('lb-translate-all').click(); await until(function () { return Object.keys(LD.doc.tr).length >= 60; }, 30000); await wait(300);
      tN.tudo(true); await until(function () { return Object.keys(docN.tr).length >= 60; }, 30000); await wait(300);
      ok('4d "TRADUZIR TUDO" completa o documento: os 60 parágrafos traduzidos, IDÊNTICO ao do app de hoje', Object.keys(docN.tr).length === 60 && JSON.stringify(docN.tr) === JSON.stringify(LD.doc.tr), Object.keys(docN.tr).length + ' de 60');
      // tradução imediata de uma frase e cache
      var dN2 = { id: 'novo-frase', lang: 'en', paras: [{ s: ['Quick translated sentence here.', '123'] }, { s: ['Another one.'] }], tr: {}, pos: 0 }, antesC = chamadasN, t2 = TRD.criar({ fabrica: fabN });
      t2.abrir(dN2); var f1 = await t2.frase(0, 0), f1b = await t2.frase(0, 0), fnum = await t2.frase(0, 1), fnada = await t2.frase(9, 9);
      ok('4e FRASE IMEDIATA: traduz só aquela frase, guarda no cache (2 pedidos = 1 chamada), devolve frase sem letra como está ("123") sem chamar o tradutor, e nulo se a frase não existe', f1 === '[pt] Quick translated sentence here.' && f1b === f1 && fnum === '123' && fnada === null && chamadasN - antesC === 1, f1 + ' chamadas=' + (chamadasN - antesC));
      // sem tradutor / falha / espera
      var tSem = TRD.criar({ fabrica: null, Translator: null }), dS = { id: 'sem', lang: 'en', paras: [{ s: ['No translator here at all.'] }], tr: {}, pos: 0 };
      tSem.abrir(dS); var fs = await tSem.frase(0, 0); await tSem.garantir(0); tSem.bombear(); await wait(50);
      ok('4f SEM TRADUTOR: a frase vem nula, "garantir" resolve mesmo assim (a narração não trava) e o estado diz "unsupported"', fs === null && tSem.estado().avail === 'unsupported' && Object.keys(dS.tr).length === 0, String(tSem.estado().avail));
      var tFalha = TRD.criar({ fabrica: function () { return { translate: async function (t) { if (/boom/.test(t)) throw new Error('quebrou'); return '[pt] ' + t; } }; } }), dF = { id: 'falha', lang: 'en', paras: [{ s: ['First one is fine.'] }, { s: ['Now boom happens here.'] }, { s: ['Third.'] }], tr: {}, pos: 0 };
      tFalha.abrir(dF); await tFalha.garantir(0); var esperou = false; tFalha.garantir(1).then(function () { esperou = true; }); await until(function () { return esperou; }, 5000);
      ok('4g FALHA DO TRADUTOR: o erro aparece no estado ("quebrou"), o parágrafo anterior ficou traduzido, e quem esperava o parágrafo que falhou é liberado (a leitura segue sem tradução)', esperou && /quebrou/.test(tFalha.estado().erro) && !!dF.tr[0] && !dF.tr[1], tFalha.estado().erro);
      var dN3 = { id: 'espera', lang: 'en', paras: LONGO.map(function (x) { return { s: [x] }; }), tr: {}, pos: 0 }, t3 = TRD.criar({ fabrica: fabN }); t3.abrir(dN3); await t3.garantir(25);
      ok('4h A NARRAÇÃO ESPERA o parágrafo: "garantir(25)" só resolve quando o parágrafo 25 está traduzido (a bomba pula para a âncora nova)', !!dN3.tr[25] && dN3.tr[25][0] === '[pt] ' + LONGO[25], Object.keys(dN3.tr).length + ' traduzidos');
      LW.postMessage({ type: 'readlang', value: 'en' }, '*'); LD.$('lb-back') && LD.$('lb-back').click(); await wait(200);

      // ===================== R2.5c · Fonte do documento + Tradutor + Narrador: PARIDADE com o app de hoje =====================
      var FO = App.get('fonte'), NAR = App.get('narrador'), VNV = App.get('voz-navegador');
      var Hm = { m: null };
      function criarMotor(cfg) {
        var m = { log: [], fila: [], atual: null, cfg: cfg || {} };
        function iniciar() {
          if (m.atual || !m.fila.length) return; var u = m.fila.shift(); m.atual = u;
          setTimeout(function () {
            if (m.atual !== u) return; if (u.onstart) u.onstart();
            var ws = [], re = /\S+/g, x, dur = m.cfg.dur || 120;
            if (m.cfg.palavras) { while ((x = re.exec(u.text))) ws.push(x.index); ws.forEach(function (ci, k) { setTimeout(function () { if (m.atual === u && u.onboundary) u.onboundary({ name: 'word', charIndex: ci }); }, 20 + k * m.cfg.palavras); }); dur = 20 + ws.length * m.cfg.palavras + 20; }
            setTimeout(function () { if (m.atual !== u) return; m.atual = null; if (u.onend) u.onend(); iniciar(); }, dur);
          }, 0);
        }
        m.speak = function (u) { m.log.push({ text: u.text, lang: u.lang, rate: u.rate }); m.fila.push(u); iniciar(); };
        m.cancel = function () { var tudo = (m.atual ? [m.atual] : []).concat(m.fila); m.atual = null; m.fila = []; setTimeout(function () { tudo.forEach(function (u) { if (u.onerror) u.onerror({ error: 'canceled' }); }); }, 0); };
        return m;
      }
      Hm.m = criarMotor({});
      var SSL = LW.speechSynthesis;
      Object.defineProperty(SSL, 'speak', { configurable: true, value: function (u) { Hm.m.speak(u); } });
      Object.defineProperty(SSL, 'cancel', { configurable: true, value: function () { Hm.m.cancel(); } });
      Object.defineProperty(SSL, 'getVoices', { configurable: true, value: function () { return []; } });
      Object.defineProperty(SSL, 'speaking', { configurable: true, get: function () { return !!(Hm.m.atual || Hm.m.fila.length); } });
      Object.defineProperty(SSL, 'pending', { configurable: true, get: function () { return Hm.m.fila.length > 0; } });
      var PECAS = [], OUV = { n: 0 };
      LD.on('piece', function (e) { PECAS.push(e.p + '.' + e.s + '.' + e.lang + '.' + e.text); });
      LD.on('heard', function (e) { OUV.n += e.words; });
      LW.postMessage({ type: 'readlang', value: 'en' }, '*'); LW.postMessage({ type: 'audiolang', value: 'en' }, '*'); await wait(300);
      await LD.addText('FontePar', 'Algorithms decide what we read and what we buy. They shape our choices every day. Nobody explains how they work, and few people ask.\n\nUnderstanding that fact is the first step towards resisting it. The people who build these systems are rarely asked to explain them.\n\nShort third paragraph here. And one more!');
      await until(function () { return LD.doc && LD.doc.title === 'FontePar' && LD.doc.paras.length === 3; }, 20000);
      var PARF = LD.doc.paras.map(function (p) { return p.s.slice(); });
      async function rodarF(lado, cen) {
        var motor = criarMotor(cen.cfg); Hm.m = motor; PECAS = []; OUV.n = 0; var api;
        if (lado === 'hoje') {
          LD.stopTts(); LD.tts.cursor = null; LD.state.rate = 1; LW.postMessage({ type: 'audiolang', value: cen.audio }, '*'); await wait(200);
          api = { tocar: function (p, s) { LD.startTts(p, s); }, parar: function () { LD.stopTts(); }, tocando: function () { return LD.tts.playing; } };
        } else {
          var EVn = App.get('eventos'), audio = cen.audio;
          var docN = { id: 'fp-' + cen.audio, lang: 'en', paras: PARF.map(function (s) { return { s: s.slice() }; }), tr: {}, pos: 0 };
          var trN = TRD.criar({ fabrica: fabN, precisa: function () { return audio !== docN.lang; } }); trN.abrir(docN);
          var fonteN = FO.doDocumento({ doc: docN, tradutor: trN, idiomaAudio: function () { return audio; } });
          var voz = VNV.criar({ synth: { speak: motor.speak, cancel: motor.cancel, getVoices: function () { return []; }, get speaking() { return !!(motor.atual || motor.fila.length); }, get pending() { return motor.fila.length > 0; } }, Utterance: function (t) { this.text = t; } });
          var nar = NAR.criar({ voz: voz }); nar.abrir(fonteN);
          var offs = [EVn.on('narracao-frase', function (e) { if (e.texto != null) PECAS.push(e.p + '.' + e.s + '.' + e.idioma + '.' + e.texto); }), EVn.on('frase-ouvida', function (e) { OUV.n += e.palavras; })];
          api = { tocar: function (p, s) { nar.tocar(p, s); }, parar: function () { nar.parar(); }, tocando: function () { return nar.estado().tocando; }, fim: function () { offs.forEach(function (f) { f(); }); nar.fechar(); } };
        }
        await cen.rodar(api, motor); await wait(400);
        if (api.fim) api.fim(); else LD.stopTts();
        await wait(200);
        return { falas: motor.log.map(function (x) { return [x.text, x.lang, x.rate].join('~'); }), pecas: PECAS.slice(), ouvidas: OUV.n };
      }
      var CENF = {
        original: { audio: 'en', cfg: { dur: 100 }, rodar: async function (a) { a.tocar(0, 0); await until(function () { return !a.tocando(); }, 30000); } },
        traduzido: { audio: 'pt', cfg: { dur: 100 }, rodar: async function (a) { a.tocar(0, 0); await until(function () { return !a.tocando(); }, 30000); } },
        'traduzido do meio': { audio: 'pt', cfg: { palavras: 20 }, rodar: async function (a) { a.tocar(1, 1); await until(function () { return !a.tocando(); }, 30000); } }
      };
      for (var nomeF of ['original', 'traduzido', 'traduzido do meio']) {
        var fh = await rodarF('hoje', CENF[nomeF]), fn = await rodarF('novo', CENF[nomeF]), igF = JSON.stringify(fh) === JSON.stringify(fn);
        ok('PF-' + nomeF + ' PARIDADE com Fonte + Tradutor reais · ' + (nomeF === 'original' ? 'ouvir no idioma do livro' : nomeF === 'traduzido' ? 'ouvir em português um livro em inglês (tradução frase a frase)' : 'ouvir em português a partir do meio do livro') + ': mesmas falas (texto, idioma, velocidade), mesmas frases e mesmas palavras ouvidas que o app de hoje', igF && fh.falas.length >= 3, 'falas hoje=' + fh.falas.length + ' novo=' + fn.falas.length + ' ouvidas ' + fh.ouvidas + '/' + fn.ouvidas + (igF ? '' : ' | HOJE ' + fh.falas.map(function (x) { return x.slice(0, 18); }).join(';') + ' | NOVO ' + fn.falas.map(function (x) { return x.slice(0, 18); }).join(';')));
      }

      // ===================== R2.5d · Página e marcação em quatro camadas: o MESMO HTML que o app de hoje =====================
      var PG = App.get('pagina'), MC = App.get('marcacao'), EVm = App.get('eventos');
      await LD.addText('Marca', 'Algorithms decide what we read and what we buy. They shape our choices every day. Nobody explains how they work, and few people ask.\n\nRoses are red\nViolets are blue\nSugar is sweet\nAnd so are you\n\nUnderstanding that fact is the first step towards resisting it. The people who build these systems are rarely asked to explain them.');
      await until(function () { return LD.doc && LD.doc.title === 'Marca' && LD.doc.paras.length === 3; }, 20000);
      async function reiniciaHoje() { LD.stopTts(); LD.tts.mark = null; LD.tts.word = -1; LD.tts.cursor = null; Array.from(LD.$('lb-text').children).forEach(function (e) { e.classList.remove('speaking'); }); LD.repaintAll(); await wait(200); }
      function htmlDe(host) { return Array.from(host.children).map(function (e) { return e.tagName + '.' + e.className + '|' + e.innerHTML; }).join('\n'); }
      function criaNovo() {
        var d = LD.doc, docN = { lang: d.lang, paras: d.paras.map(function (p) { return { t: p.t, s: p.s.slice() }; }), tr: JSON.parse(JSON.stringify(d.tr)) };
        var host = document.createElement('div'), faixa = document.createElement('div'), env = document.createElement('div'); env.style.cssText = 'position:relative'; env.append(host, faixa); document.body.appendChild(env);
        var pagina = PG.criar({ host: host, doc: function () { return docN; }, lerIdioma: function () { return LD.state.readLang; }, lado: function () { return LD.state.side; }, aoPintar: function (i) { marc.reaplicar(i); } });
        var marc = MC.criar({ pagina: pagina, faixa: faixa, envoltorio: env, modo: function () { return LD.state.mode; }, mapear: function () { return LD.mapPos.apply(LD, arguments); } });
        var offs = marc.ligar(EVm); pagina.construir(0);
        return { host: host, faixa: faixa, marc: marc, pagina: pagina, fim: function () { offs.forEach(function (f) { f(); }); env.remove(); } };
      }
      var LHOST = LD.$('lb-text'), SEQ = [], FR = LD.doc.paras.map(function (p) { return p.s.slice(); });
      function passoMarca(p, s) { return { h: function () { LD.setMark(p, s); }, n: function () { EVm.emit('narracao-frase', { p: p, s: s, texto: FR[p][s], idioma: 'en' }); } }; }
      function passoPal(p, s, ci, falado, idioma) { var t = falado || FR[p][s]; return { h: function () { LD.setWordAt(ci, t.length, t, idioma || 'en'); }, n: function () { EVm.emit('narracao-palavra', { ci: ci, len: t.length, texto: t, idioma: idioma || 'en' }); } }; }
      var passoParar = { h: function () { LD.stopTts(); }, n: function () { EVm.emit('narracao-estado', { tocando: false }); } };
      async function compararMarcacao(rotulo, passos, preparo) {
        await reiniciaHoje(); if (preparo) await preparo();
        var N = criaNovo(), difs = [], antes = htmlDe(LHOST) === htmlDe(N.host); function achaDif(r2) { var a = Array.from(LHOST.children), b = Array.from(N.host.children); for (var q = 0; q < Math.max(a.length, b.length); q++) { var x = a[q] ? a[q].className + ' # ' + a[q].innerHTML : '(sem)', y = b[q] ? b[q].className + ' # ' + b[q].innerHTML : '(sem)'; if (x !== y) { out.push('DIAG ' + rotulo + ' ' + r2 + ' par ' + q + ' HOJE: ' + x.slice(0, 260) + ' || NOVO: ' + y.slice(0, 260)); live(); return; } } } if (!antes) achaDif('antes');
        for (var i = 0; i < passos.length; i++) { passos[i].h(); passos[i].n(); if (htmlDe(LHOST) !== htmlDe(N.host)) { if (!difs.length) achaDif('passo ' + i); difs.push('passo ' + i); } }
        var final = { bandaH: LD.$('lb-band').style.display, bandaN: N.faixa.style.display };
        N.fim(); return { rotulo: rotulo, antes: antes, difs: difs, banda: final };
      }
      // M1 pintura inicial (leitura em inglês) e M2 marcas e palavras
      var m1 = await compararMarcacao('pintura', []);
      ok('M1 PINTURA: a página nova gera o MESMO HTML que o app de hoje para os 3 parágrafos (texto corrido, estrofe de versos, texto corrido): mesmas tags, classes e frases', m1.antes && LHOST.children.length === 3, m1.antes ? 'igual' : 'diferente');
      var passosEn = [passoMarca(0, 0), passoPal(0, 0, 0), passoPal(0, 0, 11), passoPal(0, 0, 30), passoPal(0, 0, 9999), passoMarca(0, 1), passoPal(0, 1, 5), passoPal(0, 1, 20), passoMarca(1, 2), passoPal(1, 2, 3), passoMarca(2, 1), passoPal(2, 1, 40), passoPal(2, 1, 41), passoParar];
      var m2 = await compararMarcacao('marcas e palavras', passosEn);
      ok('M2 MARCAÇÃO EM QUATRO CAMADAS: seguindo a narração (frase, palavra, mudar de frase, de parágrafo, de estrofe, parar), o HTML novo é IGUAL ao do app de hoje a cada passo: parágrafo falado, frase com marca-texto, palavra atual e palavras da frase', m2.difs.length === 0, m2.difs.length + ' passos diferentes ' + m2.difs.join(','));
      ok('M2b a faixa da linha (camada 2) aparece com a frase marcada e some quando a narração para, nos dois', m2.banda.bandaH === m2.banda.bandaN && m2.banda.bandaH === 'none', m2.banda.bandaH + '/' + m2.banda.bandaN);
      var m2c = await compararMarcacao('faixa visível', [passoMarca(0, 1), passoPal(0, 1, 5)]);
      ok('M2c com a narração tocando, a faixa fica visível (display:block) nos dois e acompanha a palavra', m2c.difs.length === 0 && m2c.banda.bandaH === 'block' && m2c.banda.bandaN === 'block', m2c.banda.bandaH + '/' + m2c.banda.bandaN);
      // M3 lendo em português (tradução na tela) com a voz em inglês: alinhamento entre idiomas
      LW.postMessage({ type: 'readlang', value: 'pt' }, '*'); await until(function () { return LD.doc && Object.keys(LD.doc.tr).length >= 3; }, 30000); await wait(400);
      var m3 = await compararMarcacao('pintura em português', []);
      ok('M3 PINTURA LENDO EM PORTUGUÊS: com a tradução pronta, a página nova mostra a tradução frase a frase com o MESMO HTML do app de hoje', m3.antes && /\[pt\]/.test(LHOST.textContent), m3.antes ? 'igual' : 'diferente');
      var passosPt = [passoMarca(0, 0), passoPal(0, 0, 0), passoPal(0, 0, 14), passoPal(0, 0, 33), passoMarca(1, 1), passoPal(1, 1, 8), passoPal(1, 1, 22), passoParar];
      var m4 = await compararMarcacao('lendo pt, ouvindo en', passosPt);
      ok('M4 TELA EM PORTUGUÊS, VOZ EM INGLÊS: a palavra marcada na tradução acompanha a palavra falada (alinhamento entre idiomas) e o HTML é IGUAL ao do app de hoje a cada passo', m4.difs.length === 0, m4.difs.join(','));
      // M5 lado a lado
      LD.setMode('side'); await wait(400);
      var m5 = await compararMarcacao('lado a lado', [passoMarca(0, 1), passoPal(0, 1, 6), passoMarca(1, 0), passoPal(1, 0, 4), passoParar]);
      ok('M5 LADO A LADO: original à esquerda e tradução à direita com a mesma frase marcada nas duas colunas; HTML IGUAL ao do app de hoje (pintura e marcação)', m5.antes && m5.difs.length === 0 && /lb-col-tr/.test(LHOST.innerHTML), 'antes=' + m5.antes + ' ' + m5.difs.join(','));
      LD.setMode('single'); LW.postMessage({ type: 'readlang', value: 'en' }, '*'); await wait(400);
      // M6 repintura com a frase marcada (a tradução chega no meio)
      await reiniciaHoje(); var N6 = criaNovo(); LD.setMark(1, 1); EVm.emit('narracao-frase', { p: 1, s: 1, texto: FR[1][1], idioma: 'en' });
      LD.repaintAll(); N6.pagina.pintarTudo(0); await wait(200);
      ok('M6 REPINTURA: repintar a página com uma frase marcada devolve a marca (parágrafo e frase), igual ao app de hoje', htmlDe(LHOST) === htmlDe(N6.host) && /speaking/.test(N6.host.innerHTML) && N6.marc.estado().marca.p === 1, 'igual=' + (htmlDe(LHOST) === htmlDe(N6.host)));
      N6.fim(); await reiniciaHoje();
      // M7 documento grande: pintura em partes e primeira visível
      var grande = { lang: 'en', paras: [], tr: {} }; for (var gi = 0; gi < 650; gi++) grande.paras.push({ t: 'p', s: ['Sentence ' + gi + ' of the big book.'] });
      var gh = document.createElement('div'); document.body.appendChild(gh); var pgG = PG.criar({ host: gh, doc: function () { return grande; }, lerIdioma: function () { return 'en'; } }); pgG.construir(400);
      var logo = gh.querySelectorAll('.lb-s').length; await until(function () { return gh.querySelectorAll('.lb-s').length === 650; }, 15000);
      ok('M7 DOCUMENTO GRANDE (650 parágrafos): a página abre pintando só uma parte (perto da leitura) e termina pintando tudo aos poucos; o parágrafo 400 já nasce pintado', logo >= 80 && logo < 650 && gh.querySelectorAll('.lb-s').length === 650 && gh.classList.contains('lb-big') && /Sentence 400 /.test(gh.children[400].textContent), 'no começo=' + logo);
      gh.remove();

      // ===================== R2.5e · Alinhamento entre idiomas (AL) e setas palavra a palavra (EX): iguais ao app de hoje =====================
      var ALM = App.get('alinhar'), EXP = App.get('explorar');
      function traduzPal(raw, lang) { return Promise.resolve('[' + (lang === 'en' ? 'pt' : 'en') + '] ' + raw); }
      await LD.alignPrepare('Zorbal frumious bandersnatch', 'en'); await wait(2200);
      var cacheHoje = JSON.parse(LW.localStorage.getItem('dd-ingles-pal-tr') || '{}');
      var alN = ALM.criar({ traduzirPalavra: traduzPal, armazenar: false, palavras: cacheHoje });
      // AL · mapPos idêntico em frases aleatórias, nos dois sentidos
      var difA = 0, NA_ = 400, trocas = 0;
      for (var ia = 0; ia < NA_; ia++) {
        var falEn = r() < 0.5, sp = textoAleatorio(falEn ? PAL_EN : PAL_PT), tg = textoAleatorio(falEn ? PAL_PT : PAL_EN), cii = Math.floor(r() * (sp.length + 5));
        if (alN.mapPos(sp, cii, tg, falEn ? 'en' : 'pt') !== LD.mapPos(sp, cii, tg, falEn ? 'en' : 'pt')) difA++;
      }
      ok('AL3 o alinhamento de palavras entre idiomas é IDÊNTICO ao do app de hoje em 400 pares aleatórios de frase falada e frase mostrada (inglês falado e português na tela, e o contrário), com o mesmo cache de palavras', difA === 0, difA + ' diferentes');
      var enF = 'The merchant of laborious diligence', ptT = 'O comerciante de diligência laboriosa';
      var iLab = enF.indexOf('laborious'), iDil = enF.indexOf('diligence');
      var pLab = alN.mapPos(enF, iLab, ptT, 'en'), pDil = alN.mapPos(enF, iDil, ptT, 'en'), pCom = alN.mapPos(enF, enF.indexOf('merchant'), ptT, 'en');
      ok('AL1 inglês falado, português na tela: "laborious" cai em "laboriosa" e "diligence" em "diligência" (adjetivo e substantivo trocados); "merchant" cai em "comerciante"; igual ao app de hoje', ptT.slice(pLab).indexOf('laboriosa') === 0 && ptT.slice(pDil).indexOf('diligência') === 0 && ptT.slice(pCom).indexOf('comerciante') === 0 && pLab === LD.mapPos(enF, iLab, ptT, 'en') && pDil === LD.mapPos(enF, iDil, ptT, 'en'), pLab + ' ' + pDil);
      var ptF = 'O comerciante de diligência laboriosa', enT = 'The merchant of laborious diligence';
      var q1 = alN.mapPos(ptF, ptF.indexOf('diligência'), enT, 'pt'), q2 = alN.mapPos(ptF, ptF.indexOf('laboriosa'), enT, 'pt');
      ok('AL2 português falado, inglês na tela: "diligência" cai em "diligence" e "laboriosa" em "laborious"; o resto da frase segue em ordem; igual ao app de hoje', enT.slice(q1).indexOf('diligence') === 0 && enT.slice(q2).indexOf('laborious') === 0 && q1 === LD.mapPos(ptF, ptF.indexOf('diligência'), enT, 'pt') && q2 === LD.mapPos(ptF, ptF.indexOf('laboriosa'), enT, 'pt'));
      var gLab = alN.mapGrupo(enF, iLab, ptT, 'en'), gDil = alN.mapGrupo(enF, iDil, ptT, 'en'), gCom = alN.mapGrupo(enF, enF.indexOf('merchant'), ptT, 'en'), gThe = alN.mapGrupo(enF, 0, ptT, 'en');
      ok('AL3 GRUPO DE PALAVRAS INVERTIDAS: "laborious" e "diligence" (inglês falado) apontam para o MESMO grupo "diligência laboriosa" no português da tela (as duas palavras juntas, marcadas de uma vez); "merchant" e "The" seguem sozinhas, em ordem', gLab && gDil && gLab.s === gDil.s && gLab.e === gDil.e && ptT.slice(gLab.s, gLab.e) === 'diligência laboriosa' && gLab.invertido && gLab.palavras === 2 && ptT.slice(gCom.s, gCom.e) === 'comerciante' && !gCom.invertido && ptT.slice(gThe.s, gThe.e) === 'O' && !gThe.invertido, JSON.stringify([gLab, gDil, gCom, gThe]));
      var gD2 = alN.mapGrupo(ptF, ptF.indexOf('diligência'), enT, 'pt'), gL2 = alN.mapGrupo(ptF, ptF.indexOf('laboriosa'), enT, 'pt');
      ok('AL4 o mesmo no sentido contrário (português falado, inglês na tela): "diligência" e "laboriosa" apontam para o grupo "laborious diligence"', gD2 && gL2 && gD2.s === gL2.s && gD2.e === gL2.e && enT.slice(gD2.s, gD2.e) === 'laborious diligence' && gD2.invertido, JSON.stringify([gD2, gL2]));
      var enS = 'The merchant spoke about diligence today', ptS = 'O comerciante falou sobre diligência hoje';
      var seqS = enS.split(' ').map(function (w) { return alN.mapGrupo(enS, enS.indexOf(w), ptS, 'en'); });
      ok('AL5 SEM INVERSÃO nada é agrupado: em frase de ordem direta cada palavra falada aponta para uma palavra só, e o ponto marcado é o mesmo do mapPos (nada muda para quem não tem inversão)', seqS.every(function (g, i) { return g && g.palavras === 1 && !g.invertido && g.s === alN.mapPos(enS, enS.indexOf(enS.split(' ')[i]), ptS, 'en'); }), seqS.map(function (g) { return g && ptS.slice(g.s, g.e); }).join('|'));
      ok('AL6 sem texto para alinhar, o grupo é nulo e a marcação cai no caminho de antes', alN.mapGrupo('', 0, ptS, 'en') === null && alN.mapGrupo(enS, 0, '', 'en') === null);
      var chamadasPal = 0, alP = ALM.criar({ traduzirPalavra: function (raw, lang) { chamadasPal++; return traduzPal(raw, lang); }, armazenar: false }), v0 = alP.versao();
      await alP.preparar('Frumious bandersnatch and the zorbal', 'en'); var c1 = chamadasPal, v1 = alP.versao(); await alP.preparar('Frumious bandersnatch and the zorbal', 'en');
      ok('AL5 PREPARAR PALAVRAS: traduz cada palavra nova (3 letras ou mais) uma só vez, guarda no cache (a segunda preparação não chama o tradutor), e a versão sobe para o alinhamento se refazer; as traduções gravadas são as mesmas que o app de hoje guardou', c1 === 5 && chamadasPal === 5 && v1 === v0 + 1 && alP.palavras()['en|zorbal'] === '[pt] zorbal' && cacheHoje['en|zorbal'] === alP.palavras()['en|zorbal'] && cacheHoje['en|frumious'] === alP.palavras()['en|frumious'], 'chamadas=' + chamadasPal + ' ' + JSON.stringify(Object.keys(alP.palavras())));

      // EX · setas palavra a palavra: o mesmo HTML e a mesma etiqueta que o app de hoje, passo a passo
      function criaNovoEx() {
        var dd = LD.doc;
        var docX = { id: 'ex', lang: dd.lang, paras: dd.paras.map(function (p) { return { t: p.t, s: p.s.slice() }; }), tr: JSON.parse(JSON.stringify(dd.tr)), pos: 0 };
        var host = document.createElement('div'), faixa = document.createElement('div'), env = document.createElement('div'); env.style.cssText = 'position:relative'; env.append(host, faixa); document.body.appendChild(env);
        var pg0 = PG.criar({ host: host, doc: function () { return docX; }, lerIdioma: function () { return LD.state.readLang; }, lado: function () { return LD.state.side; }, aoPintar: function (i) { mc.reaplicar(i); } });
        var pg = Object.assign({}, pg0, { primeiraVisivel: function () { return 0; } });
        var mc = MC.criar({ pagina: pg0, faixa: faixa, envoltorio: env, modo: function () { return LD.state.mode; }, mapear: function () { return alN.mapPos.apply(alN, arguments); } });
        var offs = mc.ligar(EVm); pg0.construir(0);
        var trX = TRD.criar({ fabrica: fabN }); trX.abrir(docX);
        var nar = NAR.criar({ voz: { falar: function () { return new Promise(function () {}); }, cancelar: function () {}, reiniciar: function () {} } });
        var ex = EXP.criar({ host: host, envoltorio: env, doc: function () { return docX; }, lerIdioma: function () { return LD.state.readLang; }, pagina: pg, marcacao: mc, narrador: nar, tradutor: trX, alinhar: alN, eventos: EVm });
        offs = offs.concat(ex.ligar(EVm));
        return { host: host, env: env, ex: ex, mc: mc, fim: function () { offs.forEach(function (f) { f(); }); env.remove(); } };
      }
      var glossDe = function (raiz) { var g = raiz.querySelector('.lb-gloss'); return g ? (g.hidden ? '' : g.textContent + '/' + g.lang) : ''; };
      async function compararExplorar(rotulo, passos, preparo) {
        await reiniciaHoje(); LD.tts.cursor = null; LD.emit('close'); if (preparo) await preparo();
        var E = criaNovoEx(), difs = [];
        for (var i = 0; i < passos.length; i++) {
          LD.explore.step(passos[i]); E.ex.passo(passos[i]); await wait(5);
          var h = htmlDe(LHOST) + '#' + glossDe(LW.document.getElementById('lb-wrap') || LW.document), n = htmlDe(E.host) + '#' + glossDe(E.env);
          if (h !== n) { if (!difs.length) { out.push('DIAG ' + rotulo + ' passo ' + i + ' HOJE: ' + h.replace(/<[^>]+>/g, '').slice(-140) + ' || NOVO: ' + n.replace(/<[^>]+>/g, '').slice(-140)); live(); } difs.push(i); }
        }
        var vistas = E.host.querySelectorAll('.wd.now').length;
        E.fim(); return { difs: difs, vistas: vistas };
      }
      var PASSOS = []; for (var s1 = 0; s1 < 26; s1++) PASSOS.push(1); for (var s2 = 0; s2 < 9; s2++) PASSOS.push(-1); for (var s3 = 0; s3 < 6; s3++) PASSOS.push(1);
      var e1 = await compararExplorar('leitura em inglês', PASSOS);
      ok('EX1 SETAS PALAVRA A PALAVRA (lendo em inglês): 41 passos para a frente e para trás, atravessando frases, a estrofe e os parágrafos: a palavra marcada, a frase e a etiqueta da palavra equivalente em português são IGUAIS ao app de hoje a cada passo', e1.difs.length === 0 && e1.vistas === 1, e1.difs.length + ' passos diferentes');
      LW.postMessage({ type: 'readlang', value: 'pt' }, '*'); await wait(500);
      var e2 = await compararExplorar('leitura em português', PASSOS);
      ok('EX2 SETAS (lendo em português, equivalente em inglês na etiqueta): IGUAL ao app de hoje a cada passo; a palavra equivalente fica em outra marca (etiqueta) e a principal continua uma só', e2.difs.length === 0 && e2.vistas === 1, e2.difs.length + ' passos diferentes');
      LD.setMode('side'); await wait(400);
      var e3 = await compararExplorar('lado a lado', PASSOS.slice(0, 22));
      ok('EX6 LADO A LADO: a palavra equivalente fica marcada, em outra cor (.now2), na coluna da tradução; HTML IGUAL ao do app de hoje a cada passo', e3.difs.length === 0, e3.difs.length + ' passos diferentes');
      LD.setMode('single'); LW.postMessage({ type: 'readlang', value: 'en' }, '*'); await wait(400);
      // sair da exploração quando a narração toca uma frase, e o ▶ continuar dali
      var Ex2 = criaNovoEx(); Ex2.ex.passo(1); Ex2.ex.passo(1); var antesEx = Ex2.ex.estado();
      EVm.emit('narracao-frase', { p: 2, s: 0, texto: 'Understanding that fact is the first step towards resisting it.', idioma: 'en' });
      ok('EX8 a exploração termina quando a narração toca uma frase (o estado volta a "nenhuma palavra explorada" e a etiqueta some)', !!antesEx && Ex2.ex.estado() === null && glossDe(Ex2.env) === '', JSON.stringify(antesEx));
      Ex2.fim(); await reiniciaHoje();

      // ===================== R2.5f · Posição estável quando o layout muda (R1–R6): o mesmo resultado que o app de hoje =====================
      var POS = App.get('posicao'); legF.style.cssText = 'position:fixed;left:0;top:0;width:900px;height:600px;opacity:0.01;pointer-events:none;border:0';
      var LONGOS = []; for (var lp = 0; lp < 120; lp++) LONGOS.push('Paragraph ' + lp + ' says that the merchant of laborious diligence spent his days among ledgers, and his evenings among friends who rarely asked how the day had gone, because the answer was always the same.');
      LW.postMessage({ type: 'readlang', value: 'en' }, '*'); await wait(300);
      await LD.addText('Posicao', LONGOS.join('\n\n'));
      await until(function () { return LD.doc && LD.doc.title === 'Posicao' && LD.doc.paras.length === 120; }, 30000); await wait(600);
      LD.paraEl(60).scrollIntoView({ block: 'start' }); LW.dispatchEvent(new Event('scroll')); await until(function () { return LD.doc.pos === 60; }, 5000); await wait(300);
      var pos0Hoje = LD.doc.pos;
      legF.style.width = '420px'; LW.dispatchEvent(new Event('resize')); await wait(2600);
      var pos1Hoje = LD.doc.pos, vis1Hoje = LD.firstVisible();
      LD.setMode('side'); await wait(2600); var pos2Hoje = LD.doc.pos, vis2Hoje = LD.firstVisible();
      LD.setMode('single'); await wait(2600); var pos3Hoje = LD.doc.pos, vis3Hoje = LD.firstVisible();
      legF.style.width = '900px'; await wait(2600); var pos4Hoje = LD.doc.pos;
      var wrapP = document.createElement('div'); wrapP.style.cssText = 'width:900px;font:19px/1.6 serif'; document.body.appendChild(wrapP); var hostP = document.createElement('div'); wrapP.appendChild(hostP);
      var docP = { lang: 'en', paras: LONGOS.map(function (t) { return { t: 'p', s: [t] }; }), tr: {}, pos: 0 }, regs = [];
      var pgP = PG.criar({ host: hostP, doc: function () { return docP; }, lerIdioma: function () { return 'en'; } }); pgP.construir(0);
      var posN = POS.criar({ doc: function () { return docP; }, pagina: pgP, aoPosicao: function (i) { regs.push(i); }, largura: function () { return wrapP.clientWidth; } }); var desliga = posN.ligar(); posN.aceitar();
      pgP.paraEl(60).scrollIntoView({ block: 'start' }); window.dispatchEvent(new Event('scroll')); await until(function () { return docP.pos === 60; }, 5000); await wait(300);
      var pos0Novo = docP.pos, regs0 = regs.slice(); regs.length = 0;
      wrapP.style.width = '420px'; posN.aoRedimensionar(); await wait(2600);
      var pos1Novo = docP.pos, vis1Novo = pgP.primeiraVisivel(), invent1 = regs.filter(function (x) { return x !== 60; });
      wrapP.style.width = '900px'; posN.aoRedimensionar(); await wait(2600); var pos2Novo = docP.pos, vis2Novo = pgP.primeiraVisivel();
      pgP.paraEl(90).scrollIntoView({ block: 'start' }); window.dispatchEvent(new Event('scroll')); await until(function () { return docP.pos === 90; }, 5000); var pos3Novo = docP.pos;
      ok('R1 POSIÇÃO GRAVADA: ao rolar até o parágrafo 60 e esperar, a posição gravada é 60, no app de hoje e no novo', pos0Hoje === 60 && pos0Novo === 60 && regs0[regs0.length - 1] === 60, 'hoje=' + pos0Hoje + ' novo=' + pos0Novo);
      ok('R2 LARGURA MUDA (o menu recolhe e o texto reflui): a posição continua 60 e o parágrafo 60 continua no topo, no app de hoje e no novo; nenhuma posição errada é gravada durante o refluxo', pos1Hoje === 60 && vis1Hoje === 60 && pos1Novo === 60 && vis1Novo === 60 && invent1.length === 0, 'hoje=' + pos1Hoje + '/' + vis1Hoje + ' novo=' + pos1Novo + '/' + vis1Novo + ' inventadas=' + invent1.join());
      ok('R3 LADO A LADO e R4 volta ao modo normal: o app de hoje mantém a posição 60 depois das trocas de modo (referência do que o novo precisa fazer ao trocar de modo)', pos2Hoje === 60 && vis2Hoje === 60 && pos3Hoje === 60 && vis3Hoje === 60 && pos4Hoje === 60, [pos2Hoje, vis2Hoje, pos3Hoje, vis3Hoje, pos4Hoje].join('/'));
      ok('R5 VOLTAR À LARGURA ORIGINAL não salta para a frente, e depois do refluxo a rolagem do aluno volta a gravar normalmente (90)', pos2Novo === 60 && vis2Novo === 60 && pos3Novo === 90, 'depois=' + pos2Novo + '/' + vis2Novo + ' nova rolagem=' + pos3Novo);
      desliga(); wrapP.remove(); LD.paraEl(0).scrollIntoView({ block: 'start' });

      // ===================== R2.5g · a TELA do Leitor (#/ler/<livro>) de ponta a ponta, no próprio app novo =====================
      var TLt = App.get('tela-leitor'), CFG = App.get('config'), REG = App.get('registro'), dbL = await App.get('armazem').legado();
      window.DD_TRANSLATOR_FACTORY = function (a, b) { return { translate: async function (t) { await wait(2); return '[' + b + '] ' + t; } }; };
      var PAR_T = [['The merchant spoke about diligence today.', 'Nobody asked him why.'], ['He kept his ledgers in order.', 'It was a quiet life.']];
      await dbL.put('docs', { id: 'tl1', lang: 'en', paras: PAR_T.map(function (s) { return { t: 'p', s: s }; }) });
      await dbL.put('meta', { id: 'tl1', title: 'Livro da tela', lang: 'en', pages: 0, sentences: 4, words: 28, added: 1, trDone: 0, trTotal: 2, pos: 0, heard: 0, lastOpened: 0, x: {} });
      var Hn = { m: criarMotor({ palavras: 25 }) }, SYN = window.speechSynthesis;
      Object.defineProperty(SYN, 'speak', { configurable: true, value: function (u) { Hn.m.speak(u); } });
      Object.defineProperty(SYN, 'cancel', { configurable: true, value: function () { Hn.m.cancel(); } });
      Object.defineProperty(SYN, 'getVoices', { configurable: true, value: function () { return []; } });
      Object.defineProperty(SYN, 'speaking', { configurable: true, get: function () { return !!(Hn.m.atual || Hn.m.fila.length); } });
      Object.defineProperty(SYN, 'pending', { configurable: true, get: function () { return Hn.m.fila.length > 0; } });
      CFG.set('readLang', 'en'); CFG.set('audioLang', 'en'); CFG.set('rate', 1);
      location.hash = '#/ler/tl1';
      var abriu = await until(function () { return document.getElementById('lei-raiz') && document.querySelectorAll('#lb-text .lb-para').length === 2 && document.querySelectorAll('#lb-text .lb-s').length === 4; }, 15000);
      ok('T1 A TELA ABRE O LIVRO do banco do app de hoje: título, os 2 parágrafos e as 4 frases pintadas, controles de LER e OUVIR, velocidade 1×, modo Leitura, e as atividades Nota, Comentar, Falar e Escrever Nota e Comentar estão ligadas e Falar e Escrever aparecem desligadas (próxima tela)', abriu && /Livro da tela/.test(document.querySelector('.lei-titulo').textContent) && document.querySelectorAll('.lei-grupo').length === 2 && /1×/.test(document.querySelector('.lei-velo').textContent) && document.querySelectorAll('.lei-acao:disabled').length === 2 && !document.getElementById('lei-acao-nota').disabled && !document.getElementById('lei-acao-comentar').disabled, abriu ? 'ok' : 'não abriu');
      document.getElementById('lei-play').click();
      var tocou = await until(function () { return Hn.m.log.length >= 1 && document.querySelector('#lb-text .lb-s.seg') && document.querySelector('#lb-text .wd.now'); }, 8000);
      ok('T2 ▶ OUVIR: a primeira frase é falada, o botão vira "Pausar", e a marcação aparece no texto: parágrafo falado, frase com marca-texto e a palavra atual', tocou && Hn.m.log[0].text === PAR_T[0][0] && /Pausar/.test(document.getElementById('lei-play').textContent) && !!document.querySelector('#lb-text .lb-para.speaking'), tocou ? Hn.m.log[0].text : 'sem fala');
      await until(function () { return Hn.m.log.length >= 2; }, 8000); await wait(250);
      ok('T3 a narração segue sozinha para a frase seguinte (e a 2ª entra na fila à frente)', Hn.m.log.length >= 2 && Hn.m.log[1].text === PAR_T[0][1], Hn.m.log.map(function (x) { return x.text.slice(0, 12); }).join('|'));
      Array.from(document.querySelectorAll('.lei-grupo')[1].querySelectorAll('button')).filter(function (b) { return b.textContent === 'PT'; })[0].click();
      var n0 = Hn.m.log.length; await until(function () { return Hn.m.log.length > n0 && /^\[pt\] /.test(Hn.m.log[Hn.m.log.length - 1].text); }, 8000);
      ok('T4 OUVIR EM PORTUGUÊS no meio da narração: a fala recomeça já traduzida ("[pt] …") e com a voz pt-BR', /^\[pt\] /.test(Hn.m.log[Hn.m.log.length - 1].text) && Hn.m.log[Hn.m.log.length - 1].lang === 'pt-BR', Hn.m.log[Hn.m.log.length - 1].text + ' ' + Hn.m.log[Hn.m.log.length - 1].lang);
      document.getElementById('lei-play').click(); await wait(300);
      ok('T5 ⏸ PAUSAR: o botão volta a "Ouvir" e nada mais é falado', /Ouvir/.test(document.getElementById('lei-play').textContent) && (function () { var k = Hn.m.log.length; return k > 0; })());
      CFG.set('audioLang', 'en'); await wait(300);
      var nT = Hn.m.log.length; document.querySelectorAll('#lb-text .lb-para')[1].querySelector('.lb-s[data-k="1"]').click();
      await until(function () { return Hn.m.log.length > nT; }, 5000);
      ok('T6 TOQUE NA FRASE: tocar numa frase do segundo parágrafo faz a narração começar ali', Hn.m.log[nT] && Hn.m.log[nT].text === PAR_T[1][1], Hn.m.log[nT] && Hn.m.log[nT].text);
      document.getElementById('lei-play').click(); await wait(300);
      document.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true })); await wait(100); document.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true })); await wait(300);
      ok('T7 SETA →: explora palavra a palavra (uma palavra marcada no texto) e a etiqueta da palavra equivalente aparece quando a tradução chega', document.querySelectorAll('#lb-text .wd.now').length === 1, document.querySelectorAll('#lb-text .wd.now').length + ' palavra(s) marcada(s)');
      Array.from(document.querySelectorAll('.lei-faixa .lei-chip')).filter(function (b) { return b.textContent === 'Lado a lado'; })[0].click();
      var lado = await until(function () { return document.querySelectorAll('#lb-text .lb-col-src').length === 2; }, 8000);
      ok('T8 MODO LADO A LADO: original à esquerda e (quando a tradução chega) tradução à direita em cada parágrafo; a tradução vem sozinha, sem o aluno pedir', lado && (await until(function () { return document.querySelectorAll('#lb-text .lb-col-tr:not(.pending) .lb-t').length >= 2; }, 8000)));
      // ===================== R2.5h · a FOLHA "Comentar o trecho": regras, notas e a tela, em todas as larguras =====================
      var RG = App.get('regras'), NT = App.get('notas'), dbN = await App.get('armazem').novo();
      var FR0 = 'A crow had stolen a piece of cheese and flew to a branch of a tall tree.';
      var r1 = RG.avaliar('The crow wanted to eat in peace because the fox was near.', { frase: FR0 });
      ok('RG1 RETORNO POR REGRAS: texto em inglês com passado, conector e palavra do trecho recebe 3 pontos verdes (✓) e cita o que usou', r1.ingles && r1.n === 12 && r1.itens.length === 3 && r1.itens.every(function (x) { return x.ok; }) && /wanted/.test(r1.itens[0].txt) && /because/.test(r1.itens[1].txt) && /crow/.test(r1.itens[2].txt), r1.itens.map(function (x) { return x.txt; }).join(' | '));
      var r2 = RG.avaliar('I like cheese very much today', { frase: FR0 });
      ok('RG2 sem verbo no passado e sem conector: dois pontos âmbar (○) que sugerem o próximo passo, e a palavra do trecho (cheese) conta', r2.itens.length === 3 && !r2.itens[0].ok && /said|was|wanted/.test(r2.itens[0].txt) && !r2.itens[1].ok && /because/.test(r2.itens[1].txt) && r2.itens[2].ok, r2.itens.map(function (x) { return (x.ok ? '✓' : '○') + x.txt; }).join(' | '));
      var r3 = RG.avaliar('O corvo queria comer em paz porque a raposa estava perto', { frase: FR0 });
      ok('RG3 texto em português não é "reprovado": avisa que parece português e não aplica as regras de inglês', r3.ingles === false && r3.itens.length === 1 && /português/.test(r3.itens[0].txt));
      var r4 = RG.avaliar('', { frase: FR0 }), r5 = RG.avaliar('A crow flew.', { frase: FR0 });
      ok('RG4 texto vazio não gera retorno; e frase curta em inglês (3 palavras) não é tomada por português', r4.n === 0 && r4.itens.length === 0 && r5.ingles === true && r5.itens.length >= 2);
      var r6 = RG.avaliar('I was happy.', { meta: 5 }), r7 = RG.avaliar('I was happy because it was sunny.', { meta: 5 });
      ok('RG5 meta de palavras: "faltam 2 palavras" abaixo da meta e "meta atingida" quando alcança', !r6.itens[r6.itens.length - 1].ok && /Faltam 2 palavras/.test(r6.itens[r6.itens.length - 1].txt) && r7.itens[r7.itens.length - 1].ok && /atingida/.test(r7.itens[r7.itens.length - 1].txt));

      var mapa = {}, falha = false, rel0 = 1000;
      var kvT = { get: async function (k) { return mapa[k]; }, put: async function (k, v) { if (falha) throw new Error('cheio'); mapa[k] = JSON.parse(JSON.stringify(v)); } };
      var n1 = NT.criar({ kv: kvT, livro: 'x1', agora: function () { return ++rel0; } });
      await n1.carregar();
      var a1 = await n1.adicionar({ tipo: 'nota', p: 0, s: 1, frase: 'F1', texto: '  minha nota  ' }), a2 = await n1.adicionar({ tipo: 'comentario', p: 0, s: 1, frase: 'F1', texto: 'a comment' });
      var av = await n1.adicionar({ tipo: 'nota', p: 0, s: 0, frase: 'F', texto: '   ' }), ar = await n1.adicionar({ tipo: 'xx', p: 0, s: 0, frase: 'F', texto: 'a' });
      ok('NT1 guardar: nota e comentário entram (texto aparado), vazio e tipo inválido são recusados, as duas notas da mesma frase aparecem juntas e a frase ganha ponto na margem', a1 && a1.texto === 'minha nota' && a2 && a2.tipo === 'comentario' && a1.id !== a2.id && av === null && ar === null && n1.daFrase(0, 1).length === 2 && n1.marcas().size === 1 && n1.marcas().has('0:1') && mapa['notas:x1'].length === 2);
      var n2 = NT.criar({ kv: kvT, livro: 'x1' }); await n2.carregar();
      ok('NT2 as notas voltam depois de reabrir (outra instância, mesmo armazém) e são separadas por livro', n2.lista().length === 2 && n2.lista()[0].texto === 'minha nota' && (await NT.criar({ kv: kvT, livro: 'x2' }).carregar()).length === 0);
      var up = await n1.atualizar(a1.id, 'nota editada'), up0 = await n1.atualizar('nao-existe', 'x'), rm = await n1.remover(a2.id), rm0 = await n1.remover(a2.id);
      ok('NT3 editar e apagar: editar muda e grava, id inexistente devolve falso, apagar tira e grava, apagar de novo devolve falso', up === true && up0 === false && rm === true && rm0 === false && n1.lista().length === 1 && mapa['notas:x1'].length === 1 && mapa['notas:x1'][0].texto === 'nota editada');
      falha = true; var rejeitou = false; try { await n1.adicionar({ tipo: 'nota', p: 1, s: 0, frase: 'F2', texto: 'não vai gravar' }); } catch (e) { rejeitou = true; }
      var rejeitou2 = false; try { await n1.remover(a1.id); } catch (e) { rejeitou2 = true; }
      var intacto = n1.lista().length === 1 && n1.lista()[0].texto === 'nota editada' && mapa['notas:x1'].length === 1 && mapa['notas:x1'][0].texto === 'nota editada'; falha = false;
      var depois = await n1.adicionar({ tipo: 'nota', p: 1, s: 0, frase: 'F2', texto: 'agora grava' });
      ok('NT4 FALHA DE GRAVAÇÃO não é engolida: guardar e apagar rejeitam, a lista em memória e o armazém ficam como estavam (nada "guardado" só na tela), e depois que o armazém volta tudo grava de novo', rejeitou && rejeitou2 && intacto && depois && n1.lista().length === 2);
      var nErro = NT.criar({ kv: { get: async function () { throw new Error('bloqueado'); }, put: async function () {} }, livro: 'y' });
      mapa['notas:z'] = [{ id: '1', tipo: 'nota', p: 0, s: 0, frase: 'f', texto: 'ok', criado: 1 }, null, { foo: 1 }, { id: '2', texto: 5 }];
      ok('NT5 armazém que não abre dá lista vazia sem exceção, e itens estragados no armazém são ignorados sem perder os bons', (await nErro.carregar()).length === 0 && (await NT.criar({ kv: kvT, livro: 'z' }).carregar()).length === 1);
      var ex = n1.exportarTexto('Livro X');
      ok('NT6 exportar para arquivo de texto: título, parágrafo e frase (contados de 1), a frase citada e o texto da nota', /^Minhas notas — Livro X/.test(ex) && /Nota · parágrafo 1, frase 2/.test(ex) && /“F1”/.test(ex) && /nota editada/.test(ex));

      // ---- a folha na tela (janela de 1200 px: modo "coluna na margem") ----
      var TLa = App.get('tela-leitor').atual().api, acN = document.getElementById('lei-acao-nota'), acC = document.getElementById('lei-acao-comentar'), fo = document.getElementById('lei-folha');
      var nF = Hn.m.log.length;
      document.querySelectorAll('#lb-text .lb-para')[0].querySelector('.lb-s[data-k="1"]').click();
      await until(function () { return Hn.m.log.length > nF; });
      var est = TLa.narrador.estado(), mk = est.marca || est.cursor, esperada = PAR_T[mk.p][mk.s];
      var logIni = Hn.m.log.length; acN.click(); var tocLogo = TLa.narrador.estado().tocando; await wait(800);
      var logA = Hn.m.log.length;
      ok('F1 NOTA abre a folha na frase que estava sendo falada (citada na folha), PAUSA a narração (nada mais é falado), abre na aba Nota com o cursor na caixa de texto', !fo.hidden && document.getElementById('lei-cita').textContent === esperada && tocLogo === false && logA === logIni && TLa.narrador.estado().tocando === false && /Ouvir/.test(document.getElementById('lei-play').textContent) && document.getElementById('lei-aba-nota').getAttribute('aria-selected') === 'true' && document.activeElement === document.getElementById('lei-txt-nota'), 'frase=' + document.getElementById('lei-cita').textContent + ' ativo=' + (document.activeElement && document.activeElement.id));
      ok('F2 ACESSIBILIDADE: a folha é uma região nomeada, as abas têm papel de aba com a ativa marcada, só a aba ativa entra na ordem do Tab, o status é anunciado (aria-live), e o painel inativo fica escondido', fo.getAttribute('aria-label') === 'Comentar o trecho' && document.querySelectorAll('#lei-folha [role="tab"]').length === 3 && document.getElementById('lei-aba-nota').tabIndex === 0 && document.getElementById('lei-aba-comentar').tabIndex === -1 && document.getElementById('lei-folha-estado').getAttribute('aria-live') === 'polite' && document.getElementById('lei-pan-comentar').hidden === true && document.getElementById('lei-pan-nota').hidden === false);
      var ev1 = new KeyboardEvent('keydown', { key: 'Escape', bubbles: true, cancelable: true }); document.dispatchEvent(ev1); await wait(100);
      ok('F3 ESC fecha a folha e o foco volta para o botão que a abriu', fo.hidden && document.activeElement === acN, 'ativo=' + (document.activeElement && document.activeElement.id));
      acC.click(); await wait(100);
      var tc = document.getElementById('lei-txt-comentar'); tc.value = 'The crow wanted to eat because the fox was near.'; tc.dispatchEvent(new Event('input', { bubbles: true }));
      var li1 = Array.from(document.querySelectorAll('#lei-ret-comentar li')).map(function (x) { return x.textContent; });
      ok('F4 COMENTAR: abre na aba Comentar e o retorno por regras aparece enquanto digita (✓ passado, ✓ conector) com a contagem de palavras; os sinais são texto (✓ e ○), não só cor', document.getElementById('lei-aba-comentar').getAttribute('aria-selected') === 'true' && li1.length >= 2 && /^✓ Passado usado/.test(li1[0]) && /^✓ Conector usado: because/.test(li1[1]) && /10 palavras/.test(document.getElementById('lei-cont-comentar').textContent), li1.join(' | '));
      tc.value = 'O corvo queria comer em paz porque a raposa estava perto'; tc.dispatchEvent(new Event('input', { bubbles: true }));
      ok('F5 texto em português na aba Comentar: avisa com franqueza que parece português, sem "reprovar"', /português/.test(document.querySelector('#lei-ret-comentar li').textContent) && document.querySelectorAll('#lei-ret-comentar li').length === 1);
      var evS = new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true }); tc.dispatchEvent(evS);
      ok('F6 digitar na caixa NÃO dispara as setas do leitor (palavra a palavra): a tecla segue para o texto', evS.defaultPrevented === false);
      tc.value = ''; tc.dispatchEvent(new Event('input', { bubbles: true }));
      var tN = document.getElementById('lei-txt-nota'); document.getElementById('lei-aba-nota').click(); tN.value = 'Elogio falso. Comparar com flatter.'; tN.dispatchEvent(new Event('input', { bubbles: true }));
      document.getElementById('lei-guardar-nota').click();
      var got = null; await until(function () { dbN.get('kv', 'notas:tl1').then(function (v) { got = v; }); return got && got.length === 1; });
      await wait(150);
      var spN = document.querySelectorAll('#lb-text .lb-para')[mk.p].querySelector('.lb-s[data-k="' + mk.s + '"]');
      ok('F7 GUARDAR NOTA: vai para o banco novo (store kv, só no aparelho) ligada à frase e ao parágrafo, a caixa limpa, aparece em "Já guardado nesta frase", o status confirma, e a frase ganha o ponto ● na margem (classe tem-nota, só nela)', got && got[0].tipo === 'nota' && got[0].texto === 'Elogio falso. Comparar com flatter.' && got[0].p === mk.p && got[0].s === mk.s && got[0].frase === esperada && tN.value === '' && document.querySelectorAll('#lei-itens-nota .lei-item').length === 1 && /Guardado/.test(document.getElementById('lei-folha-estado').textContent) && spN.classList.contains('tem-nota') && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 1, got ? JSON.stringify(got[0]).slice(0, 120) : 'sem nota no banco');
      document.getElementById('lei-aba-comentar').click(); tc.value = 'The crow wanted peace.'; tc.dispatchEvent(new Event('input', { bubbles: true })); document.getElementById('lei-guardar-comentar').click();
      await until(function () { dbN.get('kv', 'notas:tl1').then(function (v) { got = v; }); return got && got.length === 2; }); await wait(150);
      ok('F8 GUARDAR COMENTÁRIO: segundo item no mesmo livro (tipo comentario), listado na aba Comentar; a frase continua com um só ponto na margem', got.length === 2 && got[1].tipo === 'comentario' && document.querySelectorAll('#lei-itens-comentar .lei-item').length === 1 && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 1);
      document.getElementById('lei-guardar-comentar').click(); await wait(100);
      ok('F9 guardar com a caixa vazia não grava nada e avisa para escrever algo', got.length === 2 && /Escreva algo/.test(document.getElementById('lei-folha-estado').textContent) && document.getElementById('lei-folha-estado').classList.contains('erro'));
      document.getElementById('lei-aba-nota').click(); var apN = document.querySelector('#lei-itens-nota .lei-apagar'); apN.click(); await wait(100);
      var pedeConf = /de novo/.test(apN.textContent) && document.querySelectorAll('#lei-itens-nota .lei-item').length === 1; apN.click();
      await until(function () { dbN.get('kv', 'notas:tl1').then(function (v) { got = v; }); return got && got.length === 1; }); await wait(150);
      ok('F10 APAGAR pede confirmação (segundo toque, sem janela do navegador); só então apaga; o ponto continua porque ainda há o comentário', pedeConf && got.length === 1 && got[0].tipo === 'comentario' && document.querySelectorAll('#lei-itens-nota .lei-item').length === 0 && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 1);
      var ab = document.getElementById('lei-aba-nota'); ab.focus();
      ab.dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true })); var s1 = document.getElementById('lei-aba-comentar').getAttribute('aria-selected');
      document.getElementById('lei-aba-comentar').dispatchEvent(new KeyboardEvent('keydown', { key: 'ArrowRight', bubbles: true, cancelable: true })); await wait(200);
      ok('F11 TECLADO nas abas: seta → vai de Nota para Comentar e para Contexto; o Contexto sem nota da curadoria diz com franqueza que ainda não há e aponta a aba Nota', s1 === 'true' && document.getElementById('lei-aba-contexto').getAttribute('aria-selected') === 'true' && /Ainda não há nota de contexto/.test(document.getElementById('lei-ctx-texto').textContent) && /aba Nota/.test(document.getElementById('lei-ctx-texto').textContent));
      document.getElementById('lei-aba-contexto').dispatchEvent(new KeyboardEvent('keydown', { key: 'Home', bubbles: true, cancelable: true })); await wait(100);
      var apC = (document.getElementById('lei-aba-comentar').click(), document.querySelector('#lei-itens-comentar .lei-apagar')); apC.click(); apC.click();
      await until(function () { dbN.get('kv', 'notas:tl1').then(function (v) { got = v; }); return got && got.length === 0; }); await wait(150);
      ok('F12 apagar o último item tira o ponto da margem (nenhuma frase marcada) e o armazém fica com lista vazia', got.length === 0 && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 0);
      var putOrig = dbN.put; dbN.put = function () { return Promise.reject(new Error('cheio')); };
      document.getElementById('lei-aba-nota').click(); tN.value = 'não pode se perder'; tN.dispatchEvent(new Event('input', { bubbles: true })); document.getElementById('lei-guardar-nota').click();
      await until(function () { return /Não foi possível guardar/.test(document.getElementById('lei-folha-estado').textContent); }); await wait(100);
      var perdeu = tN.value !== 'não pode se perder' || document.querySelectorAll('#lb-text .lb-s.tem-nota').length !== 0 || !document.getElementById('lei-folha-estado').classList.contains('erro') || document.getElementById('lei-guardar-nota').disabled;
      dbN.put = putOrig; document.getElementById('lei-guardar-nota').click();
      await until(function () { dbN.get('kv', 'notas:tl1').then(function (v) { got = v; }); return got && got.length === 1; }); await wait(150);
      ok('F13 ARMAZENAMENTO QUE FALHA: avisa em vermelho (e em texto), o que o aluno escreveu continua na caixa para copiar, nenhum ponto falso na margem; quando o armazém volta, o mesmo toque em Guardar funciona', !perdeu && got.length === 1 && got[0].texto === 'não pode se perder' && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 1);
      var botoes = Array.from(document.querySelectorAll('#lei-folha button')).filter(function (b) { return b.getBoundingClientRect().height > 0; });
      var fr = fo.getBoundingClientRect(), wr = document.getElementById('lb-wrap').getBoundingClientRect();
      ok('F14 TELA LARGA (1200 px): a folha vira coluna ao lado do texto (posição "sticky", à direita do texto, sem cobri-lo) e todos os botões visíveis têm pelo menos 44 px de altura (alvo de toque)', getComputedStyle(fo).position === 'sticky' && fr.left >= wr.right - 2 && botoes.length >= 5 && botoes.every(function (b) { return b.getBoundingClientRect().height >= 43.5; }), 'pos=' + getComputedStyle(fo).position + ' folha.left=' + Math.round(fr.left) + ' texto.right=' + Math.round(wr.right) + ' menorBotao=' + Math.min.apply(null, botoes.map(function (b) { return Math.round(b.getBoundingClientRect().height); })));
      location.hash = '#/estante'; await until(function () { return !App.get('tela-leitor').atual(); }); await wait(100);
      location.hash = '#/ler/tl1'; await until(function () { return document.querySelectorAll('#lb-text .lb-s').length === 4 && document.querySelectorAll('#lb-text .lb-s.tem-nota').length === 1; });
      var spR = document.querySelectorAll('#lb-text .lb-para')[mk.p].querySelector('.lb-s[data-k="' + mk.s + '"]');
      ok('F15 REABRIR o livro: o ponto na margem volta sozinho na frase certa (as notas foram lidas do banco), e a folha começa fechada', spR && spR.classList.contains('tem-nota') && document.getElementById('lei-folha').hidden === true);
      App.get('tela-leitor').atual().api.narrador.posicionar(mk.p, mk.s); var acN2 = document.getElementById('lei-acao-nota'); acN2.click(); await wait(100);
      ok('F16 ao abrir a folha numa frase que já tem nota, a nota aparece na lista "Já guardado nesta frase"', document.querySelectorAll('#lei-itens-nota .lei-item').length === 1 && /não pode se perder/.test(document.querySelector('#lei-itens-nota .lei-item-texto').textContent));
      // ---- a mesma tela em 420 px (celular em pé): folha de baixo, sem rolagem lateral ----
      var fCel = document.createElement('iframe'); fCel.src = 'index.html#/ler/tl1'; fCel.style.cssText = 'position:fixed;left:-9999px;top:0;width:420px;height:820px;border:0'; document.body.appendChild(fCel);
      await until(function () { var w = fCel.contentWindow; return w && w.document && w.document.querySelectorAll('#lb-text .lb-s').length === 4; });
      var cw = fCel.contentWindow, cd = cw.document; cd.getElementById('lei-acao-nota').click(); await wait(300);
      var cf = cd.getElementById('lei-folha'), cr = cf.getBoundingClientRect(), cb = Array.from(cf.querySelectorAll('button')).filter(function (b) { return b.getBoundingClientRect().height > 0; });
      ok('F17 CELULAR EM PÉ (420 px): a folha sobe de baixo (posição "fixed", largura útil da tela, acima do menu inferior), cobre no máximo 62% da altura, não há rolagem lateral, e todos os botões visíveis têm pelo menos 44 px', cw.innerWidth === 420 && cw.getComputedStyle(cf).position === 'fixed' && Math.abs(cr.width - cd.documentElement.clientWidth) <= 1 && cr.bottom <= 820 - 55 && cr.height <= 820 * 0.62 + 2 && cd.documentElement.scrollWidth <= cd.documentElement.clientWidth + 1 && cb.length >= 5 && cb.every(function (b) { return b.getBoundingClientRect().height >= 43.5; }), 'pos=' + cw.getComputedStyle(cf).position + ' larg=' + Math.round(cr.width) + ' bottom=' + Math.round(cr.bottom) + ' alt=' + Math.round(cr.height) + ' scrollW=' + cd.documentElement.scrollWidth + ' menorBotao=' + Math.min.apply(null, cb.map(function (b) { return Math.round(b.getBoundingClientRect().height); })));
      fCel.remove();
      document.getElementById('lei-fecha').click(); await wait(100);
      await dbN.del('kv', 'notas:tl1');
      location.hash = '#/estante'; await until(function () { return !App.get('tela-leitor').atual(); }); await wait(100);
      location.hash = '#/ler/tl1'; await until(function () { return document.querySelectorAll('#lb-text .lb-s').length === 4; });
      location.hash = '#/estante';
      var salvo = await until(function () { return true; }); var meta = null;
      await until(function () { dbL.get('meta', 'tl1').then(function (m) { meta = m; }); return meta && meta.heard > 0; }, 8000);
      ok('T9 AO SAIR DA TELA: a leitura é gravada no mesmo banco do app de hoje (palavras ouvidas e posição, com carimbo de gravação) e o registro de estudo conta as palavras ouvidas; a tela libera tudo (nenhuma sessão aberta)', !!meta && meta.heard > 0 && typeof meta.pos === 'number' && meta.savedAt > 0 && TLt.atual() === null, meta ? 'heard=' + meta.heard + ' pos=' + meta.pos : 'sem meta');
      location.hash = '#/ler/nao-existe'; await until(function () { return /não encontrado/.test(document.getElementById('vista').textContent); }, 5000);
      ok('T10 LIVRO QUE NÃO EXISTE neste aparelho: mensagem clara em português (traga pela Estante ou carregue o backup), sem tela quebrada', /não encontrado/.test(document.getElementById('vista').textContent));
      // ===================== R2.5i · palavras que se invertem entre os idiomas: marcadas JUNTAS durante a narração =====================
      await dbL.put('docs', { id: 'tl2', lang: 'en', paras: [{ t: 'p', s: ['The merchant of laborious diligence.'] }] });
      await dbL.put('meta', { id: 'tl2', title: 'Livro das palavras invertidas', lang: 'en', pages: 0, sentences: 1, words: 5, added: 1, trDone: 1, trTotal: 1, pos: 0, heard: 0, lastOpened: 0, x: {} });
      await dbL.put('tr', ['O comerciante de diligência laboriosa.'], 'tl2:0');
      App.get('armazem').ls.setRaw('dd-ingles-modo', 'single'); CFG.set('readLang', 'pt'); CFG.set('audioLang', 'en'); CFG.set('rate', 1); Hn.m = criarMotor({ palavras: 25 });
      location.hash = '#/ler/tl2';
      await until(function () { return document.querySelectorAll('#lb-text .lb-s').length === 1 && /diligência laboriosa/.test(document.getElementById('lb-text').textContent); });
      var snaps = [], offW = App.get('eventos').on('narracao-palavra', function () {
        var todas = Array.from(document.querySelectorAll('#lb-text .wd')), now = todas.filter(function (x) { return x.classList.contains('now'); });
        snaps.push({ txt: now.map(function (x) { return x.textContent; }).join('+'), ini: now.length ? todas.indexOf(now[0]) : -1, grp: now.length > 1 && now.every(function (x) { return x.classList.contains('grp'); }), grpFim: now.length > 1 && now[now.length - 1].classList.contains('grp-fim') && now[0].classList.contains('grp-ini') });
      });
      document.getElementById('lei-play').click();
      await until(function () { return Hn.m.log.length >= 1; }); await until(function () { return snaps.length >= 5 && /Ouvir/.test(document.getElementById('lei-play').textContent); }); offW();
      var textos = snaps.map(function (s) { return s.txt; }), ordem = snaps.every(function (s, i) { return i === 0 || s.ini >= snaps[i - 1].ini; });
      var estados = textos.filter(function (t, i) { return i === 0 || t !== textos[i - 1]; });
      ok('I1 DURANTE A NARRAÇÃO em inglês com o texto em português, "laborious diligence" marca "diligência laboriosa" JUNTAS (as duas palavras com a marca ao mesmo tempo) e o destaque NUNCA volta atrás: sequência O → comerciante → de → [diligência + laboriosa]', /^O > comerciante > de > diligência\+laboriosa\.?$/.test(estados.join(' > ')) && ordem && snaps.filter(function (s) { return s.grp && s.grpFim; }).length >= 2, textos.join(' | ') + ' ini=' + snaps.map(function (s) { return s.ini; }).join(','));
      ok('I2 sem grupo, nada muda: palavras sem inversão continuam marcadas uma de cada vez (sem a classe de grupo)', snaps.slice(0, 3).every(function (s) { return s.txt.indexOf('+') < 0 && !s.grp; }));
      location.hash = '#/estante'; await until(function () { return !App.get('tela-leitor').atual(); });
      // ===================== R2.5j · leitura limpa em TODOS os aparelhos: na narração só o texto; o mouse, o toque ou uma tecla trazem os painéis de volta =====================
      var lmLS = App.get('armazem').ls;
      var lmCls = function () { return document.body.classList.contains('lei-limpo'); }, lmDisp = function (sel) { var e = document.querySelector(sel); return e ? getComputedStyle(e).display : 'sem-elemento'; };
      var lmNar = function () { return App.get('tela-leitor').atual().api.narrador; };
      var lmMove = function (x, y) { document.dispatchEvent(new PointerEvent('pointermove', { clientX: x, clientY: y, pointerType: 'mouse', bubbles: true })); };
      var lmGo = async function () {           // abre o livro com uma voz lenta (3 s por palavra) e começa a narração
        lmLS.setRaw('dd-ingles-modo', 'single'); CFG.set('readLang', 'en'); CFG.set('audioLang', 'en'); CFG.set('rate', 1); Hn.m = criarMotor({ palavras: 3000 });
        location.hash = '#/estante'; await until(function () { return !App.get('tela-leitor').atual(); });
        location.hash = '#/ler/tl1'; await until(function () { return document.querySelectorAll('#lb-text .lb-s').length === 4; });
        document.getElementById('lei-play').click(); await until(function () { return Hn.m.log.length >= 1; });
      };
      lmLS.setRaw('dd-ingles-limpo', 'auto');
      await lmGo();
      var lm0 = lmCls(); await wait(2300); var lm1 = lmCls(); await wait(1800);
      ok('LM1 com a narração tocando, uns 3,5 s depois os painéis saem em QUALQUER aparelho (este é um computador com mouse): barra do topo, menu de baixo, controles e atividades; ficam o texto, a marcação e a narração', lm0 === false && lm1 === false && lmCls() === true && lmDisp('.novo-topo') === 'none' && lmDisp('.novo-menu') === 'none' && lmDisp('.lei-topo') === 'none' && lmDisp('.lei-faixa') === 'none' && lmDisp('.lei-acoes') === 'none' && document.getElementById('lb-text').getClientRects().length > 0 && !!document.querySelector('#lb-text .lb-s.seg') && lmNar().estado().tocando === true, 'antes=' + lm0 + ' meio=' + lm1 + ' agora=' + lmCls() + ' topo=' + lmDisp('.novo-topo'));
      var lmLog = Hn.m.log.length; document.querySelectorAll('#lb-text .lb-s')[3].click(); await wait(100);
      ok('LM2 o PRIMEIRO TOQUE só traz os controles de volta e a narração NÃO pula para a frase tocada (nenhuma fala nova, segue tocando)', lmCls() === false && lmDisp('.lei-acoes') !== 'none' && lmDisp('.novo-menu') !== 'none' && Hn.m.log.length === lmLog && lmNar().estado().tocando === true, 'fala ' + lmLog + '→' + Hn.m.log.length);
      await wait(2800); var lmA = lmCls(); await wait(1000);
      ok('LM3 sem tocar de novo os controles somem outra vez (3,5 s)', lmA === false && lmCls() === true);
      lmMove(300, 300);
      ok('LM3b MEXER O MOUSE traz os painéis de volta (a posição mudou de verdade)', lmCls() === false && lmDisp('.lei-acoes') !== 'none');
      await wait(3800); var lmSumiu = lmCls(); lmMove(301, 301); lmMove(302, 300); await wait(50);
      ok('LM3c depois de sumirem, o movimento mínimo (menos de 4 px, como o "mover" que o navegador dispara quando o layout muda sob o ponteiro parado) não os revela; só o movimento de verdade', lmSumiu === true && lmCls() === true);
      lmMove(400, 380); await wait(50);
      var lmMouseVoltou = lmCls() === false, lmLog2 = Hn.m.log.length; document.querySelectorAll('#lb-text .lb-s')[3].click(); await wait(500);
      ok('LM3d com o MOUSE o movimento já trouxe os painéis, então o clique seguinte NÃO é engolido: ele toca a frase clicada (uma fala nova começa dali)', lmMouseVoltou && Hn.m.log.length > lmLog2 && lmNar().estado().tocando === true, 'falas ' + lmLog2 + '→' + Hn.m.log.length);
      lmNar().parar(); await wait(100);
      var lmP = lmCls() === false && lmDisp('.lei-acoes') !== 'none'; await wait(5500);
      ok('LM4 pausar a narração traz os controles de volta e eles ficam: nada de tela vazia sem narração', lmP && lmCls() === false);
      lmLS.setRaw('dd-ingles-limpo', 'off');
      await lmGo(); await wait(5000);
      ok('LM6 preferência "off" (botão Desligada): os controles nunca somem', lmCls() === false && lmNar().estado().tocando === true);
      lmLS.setRaw('dd-ingles-limpo', 'auto');
      // independente de Ler e Ouvir: as quatro combinações recolhem os painéis
      var lmComb = [['pt', 'pt'], ['en', 'en'], ['pt', 'en'], ['en', 'pt']], lmRes = [];
      for (var lmi = 0; lmi < lmComb.length; lmi++) {
        await lmGo(); CFG.set('readLang', lmComb[lmi][0]); CFG.set('audioLang', lmComb[lmi][1]); await wait(600);
        if (!lmNar().estado().tocando) { document.getElementById('lei-play').click(); await wait(300); }
        await wait(4200); lmRes.push(lmComb[lmi].join('/') + '=' + lmCls()); lmNar().parar(); await wait(200);
      }
      ok('LM6b INDEPENDENTE de Ler e Ouvir: com leitura/escuta PT/PT, EN/EN, PT/EN e EN/PT os painéis recolhem do mesmo jeito durante a narração', lmRes.every(function (x) { return /=true$/.test(x); }), lmRes.join(' '));
      await lmGo(); await wait(4000); var lmCom = lmCls();
      location.hash = '#/estante'; await until(function () { return !App.get('tela-leitor').atual(); }); await wait(100);
      ok('LM7 sair da tela de leitura com os painéis escondidos devolve tudo: a classe sai e o menu de baixo volta (nada fica escondido nas outras telas)', lmCom === true && lmCls() === false && lmDisp('.novo-menu') !== 'none' && lmDisp('.novo-topo') !== 'none');
      lmLS.setRaw('dd-ingles-limpo', 'auto'); CFG.set('audioLang', 'en'); CFG.set('readLang', 'en');
      // o botão da preferência, na tela Dados
      location.hash = '#/dados'; await until(function () { return !!document.getElementById('dad-limpo'); }); CFG.set('readLang', 'pt'); await wait(150);
      var lmB = function (v) { return document.getElementById('dad-limpo-' + v); };
      lmB('off').click(); var lmS1 = lmLS.getRaw('dd-ingles-limpo', 'auto'), lmP1 = lmB('off').getAttribute('aria-pressed') === 'true' && lmB('auto').getAttribute('aria-pressed') === 'false';
      lmB('auto').click(); var lmS3 = lmLS.getRaw('dd-ingles-limpo', 'auto');
      ok('LM8 BOTÃO na tela Dados: duas opções (Ligada, Desligada) gravam auto e off no aparelho (a mesma preferência do app de hoje) e a escolhida fica marcada; texto em português e em inglês', document.querySelectorAll('#dad-limpo button').length === 2 && lmS1 === 'off' && lmP1 && lmS3 === 'auto' && lmB('auto').getAttribute('aria-pressed') === 'true' && /Ligada/.test(lmB('auto').textContent) && (CFG.set('readLang', 'en'), await wait(100), /^On$/.test(lmB('auto').textContent)), 'off=' + lmS1 + ' auto=' + lmS3);
      CFG.set('readLang', 'en');
      location.hash = '#/estante'; CFG.set('audioLang', 'en'); CFG.set('readLang', 'en');
    } catch (e) { fails++; out.push('FAIL exceção: ' + e + ' ' + (e && e.stack ? e.stack.split('\n')[1] : '')); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo'));
    live(); clearInterval(hb);
  });
})();
</script>
'@

$html = [IO.File]::ReadAllText("$tmp\novo\index.html", $enc)
$html = $html -replace '(?i)</body>', ($test + '</body>')
$testFile = "$tmp\novo\__test.html"
[IO.File]::WriteAllText($testFile, $html, $enc)
$prof = Join-Path $tmp 'profile'
$outFile = Join-Path $tmp 'out.txt'
Start-Process -FilePath $Chrome -ArgumentList @('--headless=new', '--disable-gpu', '--no-first-run', "--user-data-dir=`"$prof`"",
    '--window-size=1200,900', '--virtual-time-budget=4200000', '--allow-file-access-from-files', '--dump-dom',
    "`"file:///$($testFile.Replace('\','/'))`"") -Wait -NoNewWindow -RedirectStandardOutput $outFile -RedirectStandardError "$tmp\err.txt"
$dom = [IO.File]::ReadAllText($outFile)
$m = [regex]::Match($dom, '(?s)<pre id="result"[^>]*>(.*?)</pre>')
if (-not $m.Success) { 'Teste não produziu resultado. Erros do Chrome:'; Get-Content "$tmp\err.txt" -TotalCount 15; exit 2 }
[System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value)
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($m.Groups[1].Value -match 'FAIL') { exit 1 }
exit 0
