<#
  test_dispositivos.ps1 — confere os DOIS apps (o de hoje, `ingles.html`, e o novo, `novo/`) em perfis de aparelho simulados no Chrome sem tela
  (docs/10, seção 14). Não substitui testar em aparelho real; pega o que dá para pegar antes: erro de script na abertura, rolagem lateral,
  alvos de toque pequenos, tela que não cabe, recurso ausente (sem voz, sem tradutor, sem matchMedia) e a leitura limpa nos aparelhos sem mouse.

  Perfis: celular em pé (390x844) · celular deitado (844x390) · tablet (820x1180) · computador (1366x768) · TV (1920x1080, sem mouse) ·
  e-reader (600x800, sem voz, sem tradutor, sem matchMedia, em tons de cinza). O "toque" é simulado trocando a resposta de `matchMedia`
  (sem hover e sem ponteiro fino); o tamanho vem da janela do Chrome; o navegador de cada aparelho vem pelo User-Agent.
  Uso: pwsh tools\test_dispositivos.ps1 [-Chrome <caminho>] [-Perfil <parte do nome>]   (sai com 1 se alguma verificação falhar)
#>
param([string]$Chrome = 'C:\Program Files\Google\Chrome\Application\chrome.exe', [string]$Perfil = '')
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$repo = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('dd-dev-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $tmp | Out-Null
robocopy $repo $tmp /E /XD .git .github /NFL /NDL /NJH /NJS /NP | Out-Null

$uaCel = 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Mobile Safari/537.36'
$uaTab = 'Mozilla/5.0 (Linux; Android 13; SM-X700) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36'
$uaPc  = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36'
$uaTv  = 'Mozilla/5.0 (Linux; Android 11; BRAVIA 4K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/110.0.0.0 Safari/537.36 SmartTV'
$uaEr  = 'Mozilla/5.0 (X11; U; Linux armv7l) AppleWebKit/534.46 (KHTML, like Gecko) Version/5.1 Safari/534.46 Kindle/3.0'
$perfis = @(
    @{ nome = 'celular em pe';    w = 390;  h = 844;  toque = $true;  voz = $true;  tradutor = $false; cinza = $false; ua = $uaCel },
    @{ nome = 'celular pequeno';  w = 360;  h = 640;  toque = $true;  voz = $true;  tradutor = $false; cinza = $false; ua = $uaCel },
    @{ nome = 'celular deitado';  w = 844;  h = 390;  toque = $true;  voz = $true;  tradutor = $false; cinza = $false; ua = $uaCel },
    @{ nome = 'tablet';           w = 820;  h = 1180; toque = $true;  voz = $true;  tradutor = $false; cinza = $false; ua = $uaTab },
    @{ nome = 'computador';       w = 1366; h = 768;  toque = $false; voz = $true;  tradutor = $true;  cinza = $false; ua = $uaPc },
    @{ nome = 'TV';               w = 1920; h = 1080; toque = $true;  voz = $true;  tradutor = $false; cinza = $false; ua = $uaTv },
    @{ nome = 'e-reader';         w = 600;  h = 800;  toque = $true;  voz = $false; tradutor = $false; cinza = $true;  ua = $uaEr; semMatchMedia = $true }
)
if ($Perfil) { $perfis = @($perfis | Where-Object { $_.nome -like "*$Perfil*" }) }

# preâmbulo (vai no <head>, antes de qualquer script do app): coleta erros e simula o aparelho
$pre = @'
<script>
window.__ERROS = [];
window.addEventListener('error', function (e) { window.__ERROS.push(String(e.message || e)); });
window.addEventListener('unhandledrejection', function (e) { window.__ERROS.push('promessa: ' + String((e.reason && e.reason.message) || e.reason)); });
(function () {
  var P = window.__PERFIL = __PERFIL_JSON__;
  if (P.toque && !P.semMatchMedia) { var mq = window.matchMedia; window.matchMedia = function (q) { var r = mq.call(window, q); if (/hover: hover|pointer: fine/.test(q)) return { matches: false, media: q, addListener: function () {}, removeListener: function () {}, addEventListener: function () {}, removeEventListener: function () {} }; return r; }; }
  if (P.semMatchMedia) { window.matchMedia = undefined; }
  if (!P.tradutor) { try { delete window.Translator; } catch (e) {} try { Object.defineProperty(window, 'Translator', { value: undefined, configurable: true }); } catch (e) {} }
  if (!P.voz) { try { Object.defineProperty(window, 'speechSynthesis', { value: undefined, configurable: true }); } catch (e) {} window.SpeechSynthesisUtterance = undefined; }
  if (P.cinza) { document.addEventListener('DOMContentLoaded', function () { var s = document.createElement('style'); s.textContent = 'html{filter:grayscale(1)}'; document.head.appendChild(s); }); }
})();
</script>
'@

# corpo comum do teste (as funções de verificação)
$comum = @'
  var out = [], fails = 0, P = window.__PERFIL;
  function live() { var p = document.getElementById('result'); if (!p) { p = document.createElement('pre'); p.id = 'result'; p.style.cssText = 'position:fixed;left:-99999px;top:0;width:10px;height:10px;overflow:hidden'; document.body.appendChild(p); } p.textContent = out.join(String.fromCharCode(10)); }
  function ok(name, cond, extra) { if (!cond) fails++; out.push((cond ? 'PASS ' : 'FAIL ') + P.nome + ' | ' + name + (extra ? '  [' + extra + ']' : '')); live(); }
  function info(name, extra) { out.push('INFO ' + P.nome + ' | ' + name + (extra ? '  [' + extra + ']' : '')); live(); }
  function wait(ms) { return new Promise(function (r) { setTimeout(r, ms); }); }
  var hb = setInterval(function () {}, 4);
  async function until(fn, ms) { var t = Date.now(); while (Date.now() - t < (ms || 60000)) { try { if (fn()) return true; } catch (e) {} await wait(100); } return false; }
  function semRolagemLateral(d) { var de = d.documentElement; return de.scrollWidth <= de.clientWidth + 1; }
  function largos(d) { var cw = d.documentElement.clientWidth, r = []; Array.prototype.slice.call(d.querySelectorAll('body *')).forEach(function (e) { var b = e.getBoundingClientRect(); if (b.width > 0 && b.right > cw + 1) r.push((e.id ? '#' + e.id : e.tagName.toLowerCase() + '.' + String(e.className).split(' ')[0]) + '=' + Math.round(b.right)); }); return r.slice(0, 6).join(' '); }
  function visiveis(d, sel) { return Array.prototype.slice.call(d.querySelectorAll(sel)).filter(function (b) { var r = b.getBoundingClientRect(); return r.width > 0 && r.height > 0 && getComputedStyle(b).visibility !== 'hidden'; }); }
  function menores(d, sel, minimo) { return visiveis(d, sel).filter(function (b) { return b.getBoundingClientRect().height < minimo - 0.5; }); }
  // voz falsa: sem ela o navegador de teste não tem vozes. dur = ms por palavra
  function instalarVoz(w, msPorPalavra) {
    if (!w.speechSynthesis) return null; var m = { log: [], atual: null };
    Object.defineProperty(w.speechSynthesis, 'speak', { configurable: true, value: function (u) {
      m.log.push(u.text); m.atual = u; var ws = []; var re = /\S+/g, x; while ((x = re.exec(u.text))) ws.push(x.index);
      setTimeout(function () { if (m.atual !== u) return; u.onstart && u.onstart(); ws.forEach(function (ci, k) { setTimeout(function () { if (m.atual === u && u.onboundary) u.onboundary({ name: 'word', charIndex: ci }); }, 20 + k * msPorPalavra); }); setTimeout(function () { if (m.atual !== u) return; m.atual = null; u.onend && u.onend(); }, 40 + ws.length * msPorPalavra); }, 0); } });
    Object.defineProperty(w.speechSynthesis, 'cancel', { configurable: true, value: function () { var u = m.atual; m.atual = null; if (u) setTimeout(function () { u.onerror && u.onerror({ error: 'canceled' }); }, 0); } });
    Object.defineProperty(w.speechSynthesis, 'getVoices', { configurable: true, value: function () { return []; } });
    return m;
  }
'@

# ---- app novo ----
$corpoNovo = @'
<script>
(function () {
__COMUM__
  window.addEventListener('load', async function () {
    try {
      var pronto = await until(function () { return window.__appPronto; }, 60000);
      ok('N1 o app novo liga sem erro de script e com todos os módulos prontos', pronto && window.__appPronto.ok === true && window.__ERROS.length === 0, window.__ERROS.join(' ; '));
      var CFG = App.get('config'), db = await App.get('armazem').legado(), ls = App.get('armazem').ls;
      var PAR = [['The merchant spoke about diligence today.', 'Nobody asked him why.'], ['He kept his ledgers in order.', 'It was a quiet life.']];
      await db.put('docs', { id: 'dv1', lang: 'en', paras: PAR.map(function (s) { return { t: 'p', s: s }; }) });
      await db.put('meta', { id: 'dv1', title: 'Livro do aparelho', lang: 'en', pages: 0, sentences: 4, words: 28, added: 1, trDone: 0, trTotal: 2, pos: 0, heard: 0, lastOpened: 0, x: {} });
      var voz = instalarVoz(window, 3000);
      CFG.set('readLang', 'en'); CFG.set('audioLang', 'en'); CFG.set('rate', 1); ls.setRaw('dd-ingles-modo', 'single'); ls.setRaw('dd-ingles-limpo', 'auto');
      location.hash = '#/ler/dv1';
      var abriu = await until(function () { return document.querySelectorAll('#lb-text .lb-s').length === 4; }, 20000);
      ok('N2 a tela de leitura abre e pinta o livro (2 parágrafos, 4 frases)', abriu && window.__ERROS.length === 0, window.__ERROS.join(' ; '));
      ok('N3 sem rolagem lateral na leitura', semRolagemLateral(document), document.documentElement.scrollWidth + ' > ' + document.documentElement.clientWidth + ' · passam da borda: ' + largos(document));
      var peq = menores(document, '.lei-btn, .lei-acao, .novo-menu a, .novo-topo-links a', 44);
      ok('N4 todos os botões e links da leitura têm pelo menos 44 px de altura (alvo de toque)', peq.length === 0, peq.map(function (b) { return (b.textContent || b.className).slice(0, 14) + '=' + Math.round(b.getBoundingClientRect().height); }).join(' '));
      var fora = visiveis(document, '.lei-faixa .lei-btn, .lei-topo a, .lei-acao').filter(function (b) { var r = b.getBoundingClientRect(); return r.right > window.innerWidth + 1 || r.left < -1; });
      ok('N5 nenhum controle da leitura fica cortado nas laterais da tela', fora.length === 0, fora.map(function (b) { return (b.textContent || '').slice(0, 10); }).join(','));
      document.getElementById('lei-acao-nota').click(); await wait(300);
      var fo = document.getElementById('lei-folha'), fr = fo.getBoundingClientRect();
      ok('N6 a folha de notas abre e cabe na tela (não passa das bordas)', !fo.hidden && fr.left >= -1 && fr.right <= window.innerWidth + 1 && fr.bottom <= window.innerHeight + 1 && fr.top >= -1, 'folha ' + Math.round(fr.left) + ',' + Math.round(fr.top) + ' → ' + Math.round(fr.right) + ',' + Math.round(fr.bottom) + ' / janela ' + window.innerWidth + 'x' + window.innerHeight);
      var pf = menores(document, '#lei-folha button', 44);
      ok('N7 os botões da folha têm pelo menos 44 px', pf.length === 0, pf.map(function (b) { return (b.textContent || '').slice(0, 12) + '=' + Math.round(b.getBoundingClientRect().height); }).join(' '));
      document.getElementById('lei-fecha').click(); await wait(100);
      if (P.voz) {
        document.getElementById('lei-play').click(); var falou = await until(function () { return voz.log.length >= 1; }, 5000);
        ok('N8 ▶ Ouvir: a narração começa e o botão vira Pausar', falou && /Pausar/.test(document.getElementById('lei-play').textContent), voz.log[0]);
        await wait(4200); var limpa = document.body.classList.contains('lei-limpo');
        ok('N9 a leitura limpa recolhe os painéis em TODOS os aparelhos (celular, tablet, computador, TV, e-reader), durante a narração', limpa === true, 'limpo=' + limpa);
        if (limpa) { var okTop = getComputedStyle(document.querySelector('.novo-menu')).display === 'none'; document.querySelectorAll('#lb-text .lb-s')[3].click(); await wait(150); ok('N10 o toque traz os controles de volta e não pula a narração', !document.body.classList.contains('lei-limpo') && okTop && voz.log.length === 1, 'falas=' + voz.log.length); }
        document.getElementById('lei-play').click(); await wait(200);
      } else {
        var antes = window.__ERROS.length; document.getElementById('lei-play').click(); await wait(500);
        ok('N8 sem voz no aparelho (e-reader, TV simples): tocar em Ouvir não quebra a tela nem lança erro; a leitura continua', window.__ERROS.length === antes && document.querySelectorAll('#lb-text .lb-s').length === 4 && !document.body.classList.contains('lei-limpo'), window.__ERROS.join(' ; '));
      }
      CFG.set('readLang', 'pt'); await wait(500);
      var est = (document.getElementById('lei-estado') || {}).textContent || '';
      if (!P.tradutor) ok('N11 sem Tradutor no aparelho: o texto aparece no idioma original e a tela diz com clareza que este navegador não traduz', /não traduz|baixar/i.test(est) && document.querySelectorAll('#lb-text .lb-s').length === 4 && window.__ERROS.length === 0, 'estado="' + est + '"');
      else info('N11 tradutor presente neste perfil', 'estado="' + est + '"');
      location.hash = '#/estante'; await wait(300);
      ok('N12 ao sair da leitura, nada fica escondido ou quebrado (menu e topo visíveis, sem erro)', getComputedStyle(document.querySelector('.novo-menu')).display !== 'none' && getComputedStyle(document.querySelector('.novo-topo')).display !== 'none' && window.__ERROS.length === 0, window.__ERROS.join(' ; '));
    } catch (e) { fails++; out.push('FAIL ' + P.nome + ' | exceção: ' + e + ' ' + (e && e.stack ? e.stack.split('\n')[1] : '')); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo')); live(); clearInterval(hb);
  });
})();
</script>
'@

# ---- app de hoje ----
$corpoHoje = @'
<script>
(function () {
__COMUM__
  window.addEventListener('load', async function () {
    try {
      var D = window.DDLab;
      var pronto = await until(function () { return window.DDLab && window.DDLab.addText; }, 60000);
      ok('H1 o app de hoje liga sem erro de script', pronto && window.__ERROS.length === 0, window.__ERROS.join(' ; '));
      // a ESTANTE dos 9 livros na Biblioteca: cabe na largura do aparelho, com os dois botões de cada livro (Ler agora e começar a semana) à vista
      await until(function () { return document.querySelectorAll('#lb-rot .lb-rot-item').length === 9; }, 20000);
      var sec = document.getElementById('lb-outros'); if (sec) sec.open = true;      // a estante fica num bloco fechado na página inicial: um toque abre
      await wait(200);
      var linhasE = Array.prototype.slice.call(document.querySelectorAll('#lb-rot .lb-rot-item')), estoura = linhasE.filter(function (r) { var b = r.getBoundingClientRect(); return b.right > document.documentElement.clientWidth + 1 || r.scrollWidth > r.clientWidth + 1; });
      var botoesE = visiveis(document, '#lb-rot button'), forasE = botoesE.filter(function (b) { var r = b.getBoundingClientRect(); return r.right > document.documentElement.clientWidth + 1 || r.left < -1; });
      ok('H12 ESTANTE: 9 livros, cada um com "Ler agora" e "Começar a semana" visíveis; nenhuma linha nem botão passa da borda da tela e não há rolagem lateral', linhasE.length === 9 && botoesE.length === 18 && estoura.length === 0 && forasE.length === 0 && semRolagemLateral(document), 'linhas=' + linhasE.length + ' botoes=' + botoesE.length + ' estouram=' + estoura.map(function (r) { return r.dataset.slug; }).join(',') + ' fora=' + forasE.length + ' · passam da borda: ' + largos(document));
      info('H12b estante: menor altura de botão', Math.min.apply(null, botoesE.map(function (b) { return Math.round(b.getBoundingClientRect().height); })) + ' px');      var voz = instalarVoz(window, 3000);
      await D.addText('Livro do aparelho', 'The merchant spoke about diligence today. Nobody asked him why.\n\nHe kept his ledgers in order. It was a quiet life.');
      var abriu = await until(function () { return D.doc && D.doc.title === 'Livro do aparelho' && document.querySelectorAll('#lb-text .lb-s').length >= 4; }, 30000);
      ok('H2 abrir um texto: a leitura aparece com as frases', abriu && window.__ERROS.length === 0, window.__ERROS.join(' ; '));
      ok('H3 sem rolagem lateral na leitura', semRolagemLateral(document), document.documentElement.scrollWidth + ' > ' + document.documentElement.clientWidth + ' · passam da borda: ' + largos(document));
      var peq = menores(document, '#lb-reader .lb-btn', 44);
      info('H4 botões da leitura do app de hoje com menos de 44 px', peq.length + ' de ' + visiveis(document, '#lb-reader .lb-btn').length + (peq.length ? ' (menor ' + Math.min.apply(null, peq.map(function (b) { return Math.round(b.getBoundingClientRect().height); })) + ' px)' : ''));
      var fora = visiveis(document, '#lb-reader .lb-btn').filter(function (b) { var r = b.getBoundingClientRect(); return r.right > window.innerWidth + 1 || r.left < -1; });
      ok('H5 nenhum botão da leitura fica cortado nas laterais da tela', fora.length === 0, fora.map(function (b) { return (b.textContent || '').slice(0, 10); }).join(','));
      D.setMode('single'); await wait(200);
      try { localStorage.setItem('dd-ingles-limpo', 'auto'); } catch (e) {}
      if (P.voz) {
        D.startTts(0, 0); var falou = await until(function () { return voz.log.length >= 1 && D.tts.playing; }, 5000);
        ok('H6 ▶ Ouvir: a narração começa', falou, voz.log[0]);
        await wait(4200); var limpa = document.body.classList.contains('lb-limpo');
        ok('H7 a leitura limpa recolhe os painéis em TODOS os aparelhos (celular, tablet, computador, TV, e-reader), durante a narração', limpa === true, 'limpo=' + limpa);
        if (limpa) { var tok = D.tts.token; document.querySelectorAll('#lb-text .lb-s')[3].click(); await wait(150); ok('H8 o toque traz os controles de volta e não pula a narração', !document.body.classList.contains('lb-limpo') && D.tts.token === tok && voz.log.length === 1, 'falas=' + voz.log.length); }
        D.stopTts(); await wait(200);
      } else {
        var antes = window.__ERROS.length; try { D.startTts(0, 0); } catch (e) { window.__ERROS.push('startTts: ' + e); } await wait(800);
        ok('H6 sem voz no aparelho (e-reader, TV simples): tocar em Ouvir não quebra a tela nem lança erro; a leitura continua', window.__ERROS.length === antes && document.querySelectorAll('#lb-text .lb-s').length >= 4, window.__ERROS.join(' ; '));
      }
      var st = (document.getElementById('lb-status') || {}).textContent || '';
      if (!P.tradutor) {
        D.state.readLang = 'pt'; try { D.setStatus && D.setStatus(); } catch (e) {} await wait(400); st = (document.getElementById('lb-status') || {}).textContent || '';
        ok('H9 sem Tradutor no aparelho: o texto aparece no idioma original e a tela diz com clareza que este navegador não traduz', /(Sem tradutor|No translator)/i.test(st) && document.querySelectorAll('#lb-text .lb-s').length >= 4 && window.__ERROS.length === 0, 'status="' + st + '"');
      } else info('H9 tradutor presente neste perfil', 'status="' + st + '"');
      if (!P.tradutor) {
        // o livro REAL do catálogo (Epicteto) abre em português mesmo sem Tradutor no aparelho: a tradução pronta vem do catálogo
        var xhr = function (u) { return new Promise(function (res) { var r = new XMLHttpRequest(); r.open('GET', u); r.onload = function () { res(r.responseText); }; r.onerror = function () { res(''); }; r.send(); }); };
        var txtE = await xhr('assets/livros/epicteto-enchiridion.txt');
        await D.addText('Epictetus — The Enchiridion', txtE); await until(function () { return D.doc && D.doc.title === 'Epictetus — The Enchiridion'; }, 30000);
        D.doc.x = Object.assign({}, D.doc.x, { roteiro: 'epicteto-enchiridion' }); D.saveMeta(); D.state.readLang = 'pt'; D.emit('open', D.doc);
        var veio = await until(function () { return D.doc.x && D.doc.x.trCat; }, 15000); await wait(500);
        ok('H11 SEM Tradutor no aparelho, o livro real do catálogo (Epicteto) abre em português: a tradução pronta entra, o texto mostrado é a tradução e a tela declara que é automática e em revisão', veio && /impedimento para o corpo/.test(document.getElementById('lb-text').textContent) && !/Disease is an impediment/.test(document.getElementById('lb-text').textContent) && !document.getElementById('lb-cat-nota').hidden && /revisão/.test(document.getElementById('lb-cat-nota').textContent) && window.__ERROS.length === 0, 'trCat=' + (D.doc.x && D.doc.x.trCat));
      }
      ok('H10 nenhum erro de script ao longo de toda a verificação', window.__ERROS.length === 0, window.__ERROS.join(' ; '));
    } catch (e) { fails++; out.push('FAIL ' + P.nome + ' | exceção: ' + e + ' ' + (e && e.stack ? e.stack.split('\n')[1] : '')); }
    out.push('RESULTADO: ' + (fails ? fails + ' falha(s)' : 'tudo certo')); live(); clearInterval(hb);
  });
})();
</script>
'@

function Rodar($app, $htmlRel, $corpo, $p) {
    $json = ($p | ConvertTo-Json -Compress).Replace('</', '<\/')
    $html = [IO.File]::ReadAllText("$tmp\$htmlRel", $enc)
    $html = $html -replace '(?i)<head>', ('<head>' + $pre.Replace('__PERFIL_JSON__', $json))
    $html = $html -replace '(?i)</body>', ($corpo.Replace('__COMUM__', $comum) + '</body>')
    $dir = Split-Path "$tmp\$htmlRel" -Parent
    $childName = '__dev_' + $app + '.html'; $childFile = Join-Path $dir $childName
    [IO.File]::WriteAllText($childFile, $html, $enc)
    $wrap = '<!doctype html><meta charset=utf-8><body style="margin:0"><iframe id=f src="' + $childName + '" style="border:0;width:' + $p.w + 'px;height:' + $p.h + 'px"></iframe><script>setInterval(function(){try{var r=document.getElementById("f").contentDocument.getElementById("result");if(r){var p=document.getElementById("result");if(!p){p=document.createElement("pre");p.id="result";document.body.appendChild(p);}p.textContent=r.textContent;}}catch(e){}},200);</script>'
    $testFile = Join-Path $dir ('__wrap_' + $app + '.html')
    [IO.File]::WriteAllText($testFile, $wrap, $enc)
    $prof = Join-Path $tmp ('profile-' + [guid]::NewGuid().ToString('N'))
    $outFile = Join-Path $tmp ('out-' + [guid]::NewGuid().ToString('N') + '.txt')
    Start-Process -FilePath $Chrome -ArgumentList @('--headless=new', '--disable-gpu', '--no-first-run', "--user-data-dir=`"$prof`"", "--user-agent=`"$($p.ua)`"", '--force-device-scale-factor=1',
        '--window-size=2200,1500', '--virtual-time-budget=1800000', '--allow-file-access-from-files', '--dump-dom', "`"file:///$($testFile.Replace('\','/'))`"") -Wait -NoNewWindow -RedirectStandardOutput $outFile -RedirectStandardError "$tmp\err-$app.txt"
    $dom = [IO.File]::ReadAllText($outFile)
    $m = [regex]::Match($dom, '(?s)<pre id="result"[^>]*>(.*?)</pre>')
    if (-not $m.Success) { Write-Host "FAIL $($p.nome) | $app nao produziu resultado"; $script:falhou = 1; return }
    $txt = [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value)
    Write-Host $txt
    if ($txt -match '(?m)^FAIL' -or $txt -notmatch 'RESULTADO: tudo certo') { $script:falhou = 1 }
}

$script:falhou = 0
foreach ($p in $perfis) {
    "=== $($p.nome) ($($p.w)x$($p.h)) ==="
    Rodar 'novo' 'novo\index.html' $corpoNovo $p
    Rodar 'hoje' 'ingles.html' $corpoHoje $p
}
Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($script:falhou) { 'DISPOSITIVOS: ha falhas'; exit 1 } else { 'DISPOSITIVOS: tudo certo'; exit 0 }
