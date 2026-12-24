<#
  test_personagens.ps1 — vozes, cores e nomes por personagem na Primeira Noite de Noites Brancas, com o texto real do livro e voz falsa.
#>
param([string]$Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe', [string]$Cenario = '')
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dd-per-' + [guid]::NewGuid().ToString('N'))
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

  window.addEventListener('load', async function () {
    try {
      await until(function () { return window.DDLab && window.DDLab.cast; }, 60000);
      var D = window.DDLab, vozes = [{ name: 'Microsoft Daniel', lang: 'pt-BR', localService: true }, { name: 'Microsoft Maria', lang: 'pt-BR', localService: true }, { name: 'Google UK English Male', lang: 'en-GB' }, { name: 'Google US English', lang: 'en-US' }];
      window.SpeechSynthesisUtterance = function (t) { this.text = t; this.pitch = 1; };
      instalarMotor();
      Object.defineProperty(window.speechSynthesis, 'getVoices', { configurable: true, value: function () { return vozes; } });
      var usado = [], real = M; var sp = M.speak; M.speak = function (u) { usado.push({ t: u.text, v: u.voice && u.voice.name, p: u.pitch }); sp.call(M, u); };
      await D.addText('Dostoevsky — White Nights', __LIVRO__);
      await until(function () { return D.doc && D.doc.title === 'Dostoevsky — White Nights'; }, 30000); await wait(800);
      var PT = __PT__; PT.forEach(function (tr, i) { D.doc.tr[i] = tr; });
      function paragrafos() { return document.getElementById('lb-text').children; }
      async function rodada(rl, al, eVoz, dVoz) {
        D.stopTts(); msg('readlang', rl); msg('audiolang', al); await wait(400);
        usado.length = 0; M.fala.length = 0;
        var fora = 0, am = 0, peca = null;
        D.on('piece', function (e) { peca = e; });
        M.onWord = function (reg, ci) { if (rl !== al || !peca) return; var base = peca.text.indexOf(reg.texto); var els = document.querySelectorAll('.lb-s.w .wd'), k = -1; for (var i = 0; i < els.length; i++) if (els[i].classList.contains('now')) { k = i; break; } var esp = peca.text.slice(0, base + ci).split(/\s+/).filter(Boolean).length; am++; if (k !== esp) fora++; };
        D.startTts(15, 0);
        await until(function () { return usado.length > 3 && D.tts.mark && D.tts.mark.p >= 23; }, 200000); D.stopTts(); await wait(300);
        var nome = 'ler ' + rl + ' · ouvir ' + al;
        var disse = usado.map(function (x) { return x.t; }).join('');
        var esperado = []; for (var p = 15; p < 23; p++) (al === 'en' ? D.doc.paras[p].s : PT[p]).forEach(function (s) { esperado.push(s); });
        ok('PE1 ' + nome + ' · nenhum texto se perde nem se repete ao trocar de voz', disse.indexOf(esperado.join('')) === 0, disse.slice(0, 80));
        var com = function (v, p) { return usado.filter(function (x) { return x.v === v && x.p === p; }).map(function (x) { return x.t; }).join(' | '); };
        ok('PE2 ' + nome + ' · a fala dele, a narração e a fala dela saem cada uma com a sua voz e tom', com(eVoz, 1.12).length > 0 && com(eVoz, 1).length > 0 && com(dVoz, 1).length > 0 && usado.every(function (x) { return x.v === eVoz || x.v === dVoz; }), 'dele: ' + com(eVoz, 1.12).slice(0, 60) + ' · narra: ' + com(eVoz, 1).slice(0, 60) + ' · dela: ' + com(dVoz, 1).slice(0, 60));
        var gaps = []; for (var i = 1; i < M.fala.length; i++) if (M.fala[i].tIni) gaps.push(Math.round(M.fala[i].tIni - M.fala[i - 1].tFim));
        ok('PE3 ' + nome + ' · sem parada entre trechos e frases (até 120 ms)', gaps.length > 5 && Math.max.apply(null, gaps) <= 120, 'maior ' + Math.max.apply(null, gaps));
        if (rl === al) ok('PE4 ' + nome + ' · a palavra marcada continua sendo a falada através das trocas de voz (' + am + ')', am > 20 && fora === 0, fora + ' diferentes');
      }
      await rodada('en', 'en', 'Google UK English Male', 'Google US English');
      await rodada('pt', 'pt', 'Microsoft Daniel', 'Microsoft Maria');
      await rodada('en', 'pt', 'Microsoft Daniel', 'Microsoft Maria');
      var ps = paragrafos();
      ok('PE5 cada parágrafo de diálogo tem a cor e o nome de quem fala; narração sem marca', ps[19].dataset.quem === 'N' && ps[20].dataset.quem === 'S' && !ps[16].dataset.quem && !!ps[19].dataset.nome, ps[19].dataset.nome + ' / ' + ps[20].dataset.nome);
      document.getElementById('lb-elenco').click(); await wait(300); usado.length = 0; D.startTts(19, 0); await until(function () { return usado.length > 1; }, 30000); D.stopTts();
      ok('PE6 botão desliga: sem cores, sem nomes e a voz normal', !paragrafos()[19].dataset.quem && usado.every(function (x) { return x.p === 1; }) && localStorage.getItem('dd-personagens') === 'off');
    } catch (e) { fails++; out.push('FAIL exceção: ' + e + ' ' + (e && e.stack ? e.stack.split('\n')[1] : '')); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo')); live(); clearInterval(hb);
  });
})();
</script>
'@

$test = $test.Replace('__LIVRO__', (ConvertTo-Json -InputObject ([IO.File]::ReadAllText("$repo\assets\livros\dostoievski-noites-brancas.txt", $enc))))
$test = $test.Replace('__PT__', (ConvertTo-Json -Compress -Depth 5 -InputObject (([IO.File]::ReadAllText("$repo\assets\livros\dostoievski-noites-brancas.pt.json", $enc) | ConvertFrom-Json).paras)))
$test = $test.Replace('__FILTRO__', (ConvertTo-Json -InputObject $Cenario -Compress))
$html = [IO.File]::ReadAllText("$tmp\ingles.html", $enc)
$html = $html -replace '(?i)</body>', ($test + '</body>')
$testFile = "$tmp\__personagens.html"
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
