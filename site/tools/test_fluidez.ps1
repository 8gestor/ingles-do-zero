<#
  test_fluidez.ps1 — MEDE se a narração e o teleprompter do app de hoje (ingles.html) ficam sem paradas e sem diferença entre o que se ouve e o que se lê
  (docs/10, seção 15; pedido do autor em 2026-12-02: "nunca trave e nem tenha gap entre o que ouço e o que leio").

  O motor de voz é FALSO mas se comporta como o do Chrome: a primeira fala depois de ocioso demora `frio` ms para sair (voz de rede, carga da voz);
  uma fala que já estava na fila quando a anterior termina sai na hora. O tradutor é falso e demora `trad` ms por frase. O relógio é o virtual do
  Chrome sem tela, então mede a espera LÓGICA do fluxo (fila, tradução, ordem dos eventos), não o custo de CPU.
  Medidas por cenário (leitura PT/EN × escuta PT/EN × modo normal/teleprompter):
    - parada: tempo entre o FIM de uma frase falada e o COMEÇO da seguinte (meta: no máximo 120 ms, mesmo com o motor "frio" e a tradução lenta);
    - frases: todas as frases faladas, na ordem, sem pular nem repetir;
    - sincronia (teleprompter): enquanto cada palavra é falada, a linha grande mostra a MESMA frase que está sendo falada (nenhuma palavra falada
      com a frase da linha adiantada ou atrasada).
  Uso: pwsh tools\test_fluidez.ps1 [-Chrome <caminho>] [-Cenario <parte do nome>]   (sai com 1 se alguma verificação falhar)
#>
param([string]$Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe', [string]$Cenario = '')
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dd-flu-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
robocopy $repo $tmp /E /XD .git .github /NFL /NDL /NJH /NJS /NP | Out-Null

$test = @'
<script>
(function () {
  var out = [], fails = 0, FILTRO = __FILTRO__;
  function live() { var p = document.getElementById('result'); if (!p) { p = document.createElement('pre'); p.id = 'result'; p.style.cssText = 'position:fixed;left:-99999px;top:0;width:10px;height:10px;overflow:hidden'; document.body.appendChild(p); } p.textContent = out.join(String.fromCharCode(10)); }
  function ok(name, cond, extra) { if (!cond) fails++; out.push((cond ? 'PASS ' : 'FAIL ') + name + (extra ? '  [' + extra + ']' : '')); live(); }
  function info(name, extra) { out.push('INFO ' + name + (extra ? '  [' + extra + ']' : '')); live(); }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  var hb = setInterval(function () {}, 4);
  async function until(fn, ms) { var t = Date.now(); while (Date.now() - t < (ms || 60000)) { try { if (fn()) return true; } catch (e) {} await wait(50); } return false; }
  var agora = function () { return performance.now(); };

  var TRAD_MS = 150, FRIO_MS = 350, PALAVRA_MS = 110, JANELA_CANCEL_MS = 60;
  var PERFIS = { rapido: { trad: 150, frio: 350 }, lento: { trad: 900, frio: 350 }, rede: { trad: 400, frio: 900 }, muitolento: { trad: 2500, frio: 350 } };   // tradutor rápido · tradutor lento · voz de rede (partida a frio de 0,9 s)
  window.DD_TRANSLATOR_FACTORY = function (a, b) { return { translate: async function (t) { await wait(TRAD_MS); return '[' + b + '] ' + t; } }; };

  /* motor de voz que imita o do Chrome: frio na primeira fala depois de ocioso, imediato para a fala que já estava na fila */
  var M = null;
  function criarMotor() {
    var m = { fala: [], fila: [], atual: null, onWord: null, tCancel: -1e9, engolidas: 0 };
    function iniciar(daFila) {
      if (m.atual || !m.fila.length) return;
      var u = m.fila.shift(); m.atual = u; var reg = { texto: u.text, lang: u.lang, tSpeak: u.__tSpeak, tIni: 0, tFim: 0, daFila: daFila };
      m.fala.push(reg);
      setTimeout(function () {
        if (m.atual !== u) return; reg.tIni = agora(); u.onstart && u.onstart();
        var ws = [], re = /\S+/g, x; while ((x = re.exec(u.text))) ws.push(x.index);
        ws.forEach(function (ci, k) { setTimeout(function () { if (m.atual !== u) return; if (u.onboundary) u.onboundary({ name: 'word', charIndex: ci }); if (m.onWord) m.onWord(reg, ci); }, 20 + k * PALAVRA_MS); });
        setTimeout(function () { if (m.atual !== u) return; reg.tFim = agora(); m.atual = null; u.onend && u.onend(); iniciar(true); }, 40 + ws.length * PALAVRA_MS);
      }, daFila ? 0 : FRIO_MS);
    }
    m.speak = function (u) {
      u.__tSpeak = agora();
      if (u.__tSpeak - m.tCancel < JANELA_CANCEL_MS) { m.engolidas++; return; }          // defeito do Chrome: a fala some e o motor não avisa
      m.fila.push(u); iniciar(false);
    };
    m.cancel = function () { m.tCancel = agora(); var todos = (m.atual ? [m.atual] : []).concat(m.fila); m.atual = null; m.fila = []; setTimeout(function () { todos.forEach(function (u) { u.onerror && u.onerror({ error: 'canceled' }); }); }, 0); };
    return m;
  }
  function instalarMotor() {
    var S = window.speechSynthesis; M = M || criarMotor();
    Object.defineProperty(S, 'speak', { configurable: true, value: function (u) { M.speak(u); } });
    Object.defineProperty(S, 'cancel', { configurable: true, value: function () { M.cancel(); } });
    Object.defineProperty(S, 'getVoices', { configurable: true, value: function () { return []; } });
    Object.defineProperty(S, 'speaking', { configurable: true, get: function () { return !!M.atual; } });
    Object.defineProperty(S, 'pending', { configurable: true, get: function () { return M.fila.length > 0; } });
  }

  var TEXTO = 'The merchant spoke about diligence today. Nobody asked him why. He kept his ledgers in order.\n\nIt was a quiet life. The city slept below him. Every window held a candle.\n\nShe walked along the river at dawn. The water was cold and clear. Nothing disturbed the silence.\n\nThey talked until the lamps went out. Neither of them wanted to leave.\n\nYears later he remembered that night. It had changed everything for him.';
  var N_FRASES = 13;
  function msg(tipo, valor) { window.postMessage({ type: tipo, value: valor }, '*'); }

  async function cenario(rl, al, modo, n, perfil) {
    TRAD_MS = PERFIS[perfil].trad; FRIO_MS = PERFIS[perfil].frio;
    var nome = 'ler ' + rl.toUpperCase() + ' · ouvir ' + al.toUpperCase() + ' · ' + (modo === 'tele' ? 'teleprompter' : 'texto normal') + ' · ' + perfil;
    if (FILTRO && nome.toLowerCase().indexOf(FILTRO.toLowerCase()) < 0) return;
    var D = window.DDLab;
    D.stopTts && D.stopTts();
    M = criarMotor();
    msg('readlang', rl); msg('audiolang', al); await wait(300);
    var titulo = 'Fluidez ' + n;
    await D.addText(titulo, TEXTO); await until(function () { return D.doc && D.doc.title === titulo; }, 20000); await wait(500);
    // sincronia: a cada palavra falada, a linha do teleprompter tem de mostrar a frase que está sendo falada
    var pecas = {}, dessinc = 0, amostras = 0, ultimaDesc = '';
    D.on('piece', function (e) { pecas[e.text] = { p: e.p, s: e.s }; });
    M.onWord = function (reg) {
      if (modo !== 'tele') return;
      var ps = pecas[reg.texto]; if (!ps) return;
      var linha = document.getElementById('lb-tele-line'), mostrado = linha ? (linha.dataset.text || '') : '';
      var esperado = rl === D.doc.lang ? D.doc.paras[ps.p].s[ps.s] : (D.doc.tr[ps.p] && D.doc.tr[ps.p][ps.s]);
      amostras++; if (esperado != null && mostrado !== esperado) { dessinc++; ultimaDesc = 'falando "' + reg.texto.slice(0, 30) + '" · linha "' + mostrado.slice(0, 30) + '"'; }
    };
    // ADIANTAMENTO: quanto tempo a tela mostrou a frase ANTES de o áudio dela começar (a 'diferença entre o que ouço e o que leio')
    var visto = {}, texto2ps = {};
    D.doc.paras.forEach(function (p, i) { p.s.forEach(function (s, k) { texto2ps[s] = i + ':' + k; }); });
    var sonda = setInterval(function () {
      var chave = null;
      if (modo === 'tele') { var ln = document.getElementById('lb-tele-line'), tx = ln ? (ln.dataset.text || '') : ''; chave = texto2ps[tx]; if (!chave && D.doc.tr) { for (var i = 0; i < D.doc.paras.length && !chave; i++) { var tr = D.doc.tr[i]; if (tr) for (var k = 0; k < tr.length; k++) if (tr[k] === tx) { chave = i + ':' + k; break; } } } }
      else if (D.tts.mark) chave = D.tts.mark.p + ':' + D.tts.mark.s;
      if (chave && visto[chave] == null) visto[chave] = agora();
    }, 10);
    D.setMode(modo); await wait(600);
    if (!D.tts.playing) D.startTts(0, 0);
    await until(function () { return M.fala.length >= N_FRASES && !M.atual; }, 90000); await wait(300);
    D.stopTts(); await wait(300); clearInterval(sonda);
    var leads = M.fala.map(function (f, i) { var ps = pecas[f.texto]; var v = ps ? visto[ps.p + ':' + ps.s] : null; return (i === 0 || v == null) ? 0 : Math.max(0, Math.round(f.tIni - v)); }), leadMax = leads.length ? Math.max.apply(null, leads) : 0;
    var gaps = []; for (var i = 1; i < M.fala.length; i++) gaps.push(Math.round(M.fala[i].tIni - M.fala[i - 1].tFim));
    var max = gaps.length ? Math.max.apply(null, gaps) : 9999, ord = gaps.slice().sort(function (a, b) { return a - b; }), med = ord.length ? ord[Math.floor(ord.length / 2)] : 0;
    var texto = M.fala.map(function (f) { return f.texto; }), unicos = {}; texto.forEach(function (t) { unicos[t] = (unicos[t] || 0) + 1; });
    var repetidas = Object.keys(unicos).filter(function (t) { return unicos[t] > 1; }).length;
    var daFila = M.fala.filter(function (f) { return f.daFila; }).length;
    ok('FL ' + nome + ' · PARADA entre frases: no máximo 120 ms (mediana ' + med + ' ms, maior ' + max + ' ms; ' + daFila + ' de ' + (M.fala.length - 1) + ' entraram pela fila antecipada)', M.fala.length >= N_FRASES && max <= 120, 'paradas=' + gaps.join(','));
    ok('FL ' + nome + ' · ADIANTAMENTO da tela sobre o áudio: no máximo 60 ms nas frases que a narração alcança sozinha (a 1ª frase a tela mostra na hora de propósito; maior ' + leadMax + ' ms)', leadMax <= 60, 'adiantamentos=' + leads.join(','));
    ok('FL ' + nome + ' · as ' + N_FRASES + ' frases foram faladas, na ordem, sem repetir', M.fala.length === N_FRASES && repetidas === 0, M.fala.length + ' falas, ' + repetidas + ' repetidas');
    if (modo === 'tele') ok('FL ' + nome + ' · SINCRONIA: em todas as ' + amostras + ' palavras faladas a linha do teleprompter mostrava a frase que estava sendo falada', amostras > 0 && dessinc === 0, dessinc + ' fora de sincronia' + (ultimaDesc ? ' · ' + ultimaDesc : ''));
    D.$('lb-back').click(); await wait(400);
  }

  async function saltos(modo, n) {
    var nome = 'SALTOS (toque, seta, velocidade) · ' + (modo === 'tele' ? 'teleprompter' : 'texto normal');
    if (FILTRO && nome.toLowerCase().indexOf(FILTRO.toLowerCase()) < 0) return;
    var D = window.DDLab; D.stopTts && D.stopTts(); M = criarMotor(); TRAD_MS = 150; FRIO_MS = 350;
    msg('readlang', 'pt'); msg('audiolang', 'en'); await wait(300);
    var titulo = 'Saltos ' + n; await D.addText(titulo, TEXTO); await until(function () { return D.doc && D.doc.title === titulo; }, 20000); await wait(500);
    D.setMode(modo); await wait(600); if (!D.tts.playing) D.startTts(0, 0);
    await until(function () { return M.fala.length >= 3; }, 30000);
    var esperas = [], alvos = [[3, 0], [1, 1], [4, 0], [0, 2], [2, 1], [1, 0]];
    for (var i = 0; i < alvos.length; i++) {
      await wait(250 + i * 90);                                  // salta em pontos variados da fala atual
      var antes = M.fala.length, t0 = agora();
      D.startTts(alvos[i][0], alvos[i][1]);
      var veio = await until(function () { return M.fala.length > antes && M.fala[M.fala.length - 1].tIni > 0; }, 15000);
      esperas.push(veio ? Math.round(M.fala[M.fala.length - 1].tIni - t0) : 99999);
    }
    var max = Math.max.apply(null, esperas);
    ok('FL ' + nome + ' · cada salto volta a falar em até ' + (FRIO_MS + 250) + ' ms (partida a frio ' + FRIO_MS + ' ms + 250 ms); maior ' + max + ' ms; ' + M.engolidas + ' falas engolidas pelo motor logo depois do cancel()', max <= FRIO_MS + 250, 'esperas=' + esperas.join(','));
    D.stopTts(); await wait(300); D.$('lb-back').click(); await wait(400);
  }

  window.addEventListener('load', async function () {
    try {
      await until(function () { return window.DDLab && window.DDLab.addText; }, 60000);
      instalarMotor();
      var n = 0;
      var combos = [['pt', 'pt'], ['en', 'en'], ['pt', 'en'], ['en', 'pt']], perfis = ['rapido', 'lento', 'rede', 'muitolento'];
      await saltos('single', ++n); await saltos('tele', ++n);
      for (var pf = 0; pf < perfis.length; pf++) for (var m = 1; m >= 0; m--) for (var c = 0; c < combos.length; c++) await cenario(combos[c][0], combos[c][1], m ? 'tele' : 'single', ++n, perfis[pf]);
    } catch (e) { fails++; out.push('FAIL exceção: ' + e + ' ' + (e && e.stack ? e.stack.split('\n')[1] : '')); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo')); live(); clearInterval(hb);
  });
})();
</script>
'@

$test = $test.Replace('__FILTRO__', (ConvertTo-Json -InputObject $Cenario -Compress))
$html = [IO.File]::ReadAllText("$tmp\ingles.html", $enc)
$html = $html -replace '(?i)</body>', ($test + '</body>')
$testFile = "$tmp\__fluidez.html"
[IO.File]::WriteAllText($testFile, $html, $enc)
$prof = Join-Path $tmp 'profile'
$outFile = Join-Path $tmp 'out.txt'
Start-Process -FilePath $Chrome -ArgumentList @('--headless=new', '--disable-gpu', '--no-first-run', "--user-data-dir=`"$prof`"", '--window-size=1200,800',
    '--virtual-time-budget=3600000', '--allow-file-access-from-files', '--dump-dom', "`"file:///$($testFile.Replace('\','/'))`"") -Wait -NoNewWindow -RedirectStandardOutput $outFile -RedirectStandardError "$tmp\err.txt"
$dom = [IO.File]::ReadAllText($outFile)
$m = [regex]::Match($dom, '(?s)<pre id="result"[^>]*>(.*?)</pre>')
if (-not $m.Success) { 'Teste não produziu resultado. Erros do Chrome:'; Get-Content "$tmp\err.txt" -TotalCount 15; exit 2 }
$txt = [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value)
$txt
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($txt -match '(?m)^FAIL' -or $txt -notmatch 'RESULTADO: tudo certo') { exit 1 }
exit 0
