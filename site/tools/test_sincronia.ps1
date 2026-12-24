<#
  test_sincronia.ps1 — a marcação da palavra nunca volta e acompanha a fala, com uma voz falsa de ritmo irregular (pausas na pontuação),
  com e sem aviso de palavra. Uso: pwsh tools\test_sincronia.ps1 [-Cenario <parte do nome>]   (sai com 1 se alguma verificação falhar)
#>
param([string]$Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe', [string]$Cenario = '')
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dd-sin-' + [guid]::NewGuid().ToString('N'))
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
  function criarMotor(eventos) {
    var m = { fala: [], fila: [], atual: null, onWord: null, tCancel: -1e9, engolidas: 0 };
    function iniciar(daFila) {
      if (m.atual || !m.fila.length) return;
      var u = m.fila.shift(); m.atual = u; var reg = { texto: u.text, lang: u.lang, tSpeak: u.__tSpeak, tIni: 0, tFim: 0, daFila: daFila };
      m.fala.push(reg);
      setTimeout(function () {
        if (m.atual !== u) return; reg.tIni = agora(); u.onstart && u.onstart();
        var ws = [], re = /\S+/g, x; while ((x = re.exec(u.text))) ws.push(x.index);
        var tm = 20, inst = []; (u.text.match(/\S+/g) || []).forEach(function (w) { inst.push(tm); tm += (40 + 45 * w.length + (/[,;:.!?]$/.test(w) ? 650 : 0)) / (u.rate || 1); }); ws.forEach(function (ci, k) { setTimeout(function () { if (m.atual !== u) return; if (eventos !== false && u.onboundary) u.onboundary({ name: 'word', charIndex: ci }); if (m.onWord) m.onWord(reg, ci); }, inst[k]); });
        setTimeout(function () { if (m.atual !== u) return; reg.tFim = agora(); m.atual = null; u.onend && u.onend(); iniciar(true); }, tm + 20);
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

  var TEXTO = 'The merchant, of all men, spoke about diligence. So he, at the end of it, did not go.\n\nIt was a very quiet and simple life, as I see it. The old city slept, and it was cold.\n\nIf you are to be a good man, do it now. No one is in it, so we go on.';
  var N_FRASES = 6;
  function msg(tipo, valor) { window.postMessage({ type: tipo, value: valor }, '*'); }

  async function cenario(rl, al, modo, n, eventos) {
    var nome = 'ler ' + rl.toUpperCase() + ' · ouvir ' + al.toUpperCase() + ' · ' + (modo === 'tele' ? 'teleprompter' : 'texto normal') + (eventos ? ' · voz que informa a palavra' : ' · voz muda (só estimativa)');
    if (FILTRO && nome.toLowerCase().indexOf(FILTRO.toLowerCase()) < 0) return;
    var D = window.DDLab; D.stopTts && D.stopTts(); M = criarMotor(eventos);
    msg('readlang', rl); msg('audiolang', al); await wait(300);
    var titulo = 'Sinc ' + n; await D.addText(titulo, TEXTO); await until(function () { return D.doc && D.doc.title === titulo; }, 20000); await wait(500);
    D.setMode(modo); await wait(600);
    var frase = 0, topo = -1, voltas = 0, exemplo = '', amostras = 0, fora = 0, maiorFora = 0;
    function marcada() { var els = modo === 'tele' ? document.querySelectorAll('#lb-tele-line .tl-w') : document.querySelectorAll('.lb-s.w .wd'); for (var i = 0; i < els.length; i++) if (els[i].classList.contains('now')) return i; return -1; }
    if (modo === 'tele') { document.body.classList.add('paper-mode'); }
    D.on('sentence', function () { frase++; topo = -1; });
    var obs = new MutationObserver(function () { var k = marcada(); if (k < 0) return; if (k < topo) { voltas++; exemplo = 'frase ' + frase + ': ' + topo + ' -> ' + k; } topo = k; });
    obs.observe(document.body, { subtree: true, attributes: true, attributeFilter: ['class'] });
    var subAm = 0, subFora = 0;
    M.onWord = function (reg, ci) {
      if (rl !== al) { if (modo !== 'tele' || !eventos) return; var alvo = reg.texto.slice(0, ci).split(/\s+/).filter(Boolean).length, sw = Array.from(document.querySelectorAll('#lb-tele-sub .tl-sw')), at = sw.findIndex(function (x) { return x.classList.contains('now2'); }); subAm++; if (at !== alvo) subFora++; return; } var esp = reg.texto.slice(0, ci).split(/\s+/).filter(Boolean).length; var k = marcada(); amostras++; if (k !== esp) { fora++; maiorFora = Math.max(maiorFora, Math.abs(k - esp)); } };
    if (!D.tts.playing) D.startTts(0, 0);
    await until(function () { return M.fala.length >= N_FRASES && !M.atual && M.fala[M.fala.length - 1].tFim > 0; }, 200000); await wait(300);
    obs.disconnect(); D.stopTts(); await wait(300);
    ok('SI ' + nome + ' · a marcação nunca volta', voltas === 0, voltas + ' voltas' + (exemplo ? ' · ' + exemplo : ''));
    if (modo === 'tele') { var tr = document.getElementById('lb-tele-line'), dur = getComputedStyle(tr).transitionDuration; ok('SI ' + nome + ' · no tema Papel a esteira continua deslizando (a transição não é anulada)', parseFloat(dur) > 0, 'duração ' + dur); }
    if (rl === al && eventos) ok('SI ' + nome + ' · a palavra marcada é a falada (' + amostras + ' palavras)', amostras > 0 && fora === 0, fora + ' diferentes, maior distância ' + maiorFora);
    if (rl !== al && eventos && modo === 'tele') ok('SI ' + nome + ' · a linha de baixo marca a palavra falada (' + subAm + ' palavras)', subAm > 0 && subFora === 0, subFora + ' diferentes');
    D.$('lb-back').click(); await wait(400);
  }
  window.addEventListener('load', async function () {
    try {
      await until(function () { return window.DDLab && window.DDLab.addText; }, 60000);
      instalarMotor();
      var n = 0, combos = [['en', 'en'], ['pt', 'pt'], ['pt', 'en'], ['en', 'pt']];
      for (var ev = 1; ev >= 0; ev--) for (var m = 1; m >= 0; m--) for (var c = 0; c < combos.length; c++) await cenario(combos[c][0], combos[c][1], m ? 'tele' : 'single', ++n, !!ev);
    } catch (e) { fails++; out.push('FAIL exceção: ' + e); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo')); live(); clearInterval(hb);
  });
})();
</script>
'@

$test = $test.Replace('__FILTRO__', (ConvertTo-Json -InputObject $Cenario -Compress))
$html = [IO.File]::ReadAllText("$tmp\ingles.html", $enc)
$html = $html -replace '(?i)</body>', ($test + '</body>')
$testFile = "$tmp\__sincronia.html"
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
