# 10 · R2 · Motor Narrador (mapa do que existe e desenho proposto)

> **Estado: desenho APROVADO em 2026-11-22 (decisões na seção 6). Andamento: R2.1 FEITA (22/11/2026); R2.2, R2.3 e R2.4 FEITAS (23/11/2026, ver seções 8 e 9); R2.5 (Leitor) TÉCNICA FEITA (seções 10 a 12): texto, Tradutor, Fonte, página, marcação, alinhamento, setas, posição estável e a tela `#/ler/<livro>`; a folha Comentar está FEITA (seção 13); faltam as telas Escrever e Minhas notas.** Itens **(?)** restantes são decisões do autor.
> Contexto: `07-desenho-reconstrucao.md` (fase R2, motores), `08-paridade.md` (contrato: áreas `c5 c6 V X Y Z AR AL G`), `09-nucleo-novo.md` (núcleo pronto).
> **Princípio da R2: mover sem mudar o comportamento.** Melhorias vêm depois da paridade, uma por vez, com teste.

---

## 1. Mapa: o que a narração é hoje (`ingles.js`, linhas 663–949, ~290 linhas)

| Bloco | Linhas | O que faz | Acoplamentos (o que precisa de fora) |
|---|---|---|---|
| Estado `tts` | 664 | `{ playing, token, cursor, mark, word, restart, pre }` | variável única, mexida por quase todas as funções |
| Escolha de voz | 667–680 | `voiceRank`, `pickVoice`: neural > Google/rede > locais; idioma exato desempata; a voz escolhida pelo aluno vence | `synth`, `state.voices`, `LANG_TAG` |
| Modelo de ritmo | 682–685, 736–757 | velocidade média em caracteres/segundo por idioma **e por voz** (`CPS`, aprendida a cada frase); pausas ponderadas (`,` = 4, `.` = 8…); tempo acumulado por caractere e **busca binária a cada 60 ms** quando a voz não informa a palavra | só o texto e a velocidade |
| Falar uma frase | 689–769 | `speakOne` (voz neural se ativa, senão navegador), `newUtt`, `speakBrowser`: ganchos de início/palavra/fim, **fila à frente** (a próxima frase entra na fila do motor enquanto a atual toca), aprendizado de `CPS` | `DDLab.neural`, `DDLab.rateScale`, `DDLab.trainMode`, `synth.speaking/pending` |
| Marcação na tela | 771–844 | `wrapWords`, `setWordAt`, `markSpan`, `setMark`, `moveBand`, `keepInView`: 4 camadas (parágrafo, linha, frase, palavra) | **DOM**, `paraEl`, `paintPara`, `DDLab.mapPos` (alinhamento entre idiomas) |
| Texto da frase | 846–858 | `textFor`: texto no idioma de áudio; traduz só esta frase (caminho rápido) e cai no original se faltar | **tradutor** (`trSentence`, `ensureTr`, `pump`), `doc.tr` |
| **Laço de reprodução** | 860–895 | `runTts`: percorre frases, cancela por **token**, pula o que não tem letra, mantém a tradução à frente, **retoma da palavra falada** se a velocidade/voz mudou, conta palavras ouvidas, gancho de treino (repetir/shadowing/ditado), para após 3 erros seguidos | `doc`, tradução, `emit`, `scheduleMetaSave`, `DDLab.afterSentence` |
| Controle | 897–949 | `startTts`, `stopTts`, `restartCurrent`, `stepSentence` (setas), F11 | `doc`, DOM, `postParent` (casca), `firstVisible` |

**Eventos que o resto do app escuta hoje:** `sentence`, `piece`, `wordpos`, `heard`, `playstate`, `stop`, `restartspeech` (legenda, teleprompter, treino, progresso, modo foco dependem deles).

### O que isso mostra
O bloco mistura **quatro responsabilidades**: (A) *motor de voz e tempo* (sem DOM, sem livro), (B) *laço de reprodução* (precisa só de "dê-me o texto da frase N"), (C) *marcação na tela* (DOM) e (D) *tradução*. Só (A) e (B) são o Narrador; (C) é do **Leitor**; (D) vira o **serviço Tradutor** que o Leitor oferece ao Narrador por uma interface.

---

## 2. Comportamentos que PRECISAM ser preservados (viram testes)

1. **Cancelamento por token:** nenhum evento de uma fala antiga pode mexer na fala nova (parar, trocar de frase e mudar de idioma no meio).
2. **Fila à frente sem lacuna:** a frase seguinte entra na fila do motor enquanto a atual toca; só com motor que informa `speaking`/`pending` e fora dos modos de treino; se o fluxo mudou, a fila sobrando é limpa.
3. **Retomar da palavra:** trocar velocidade ou voz no meio da frase continua **da palavra falada**, nunca do começo da frase, e o destaque não volta atrás.
4. **Sem evento de palavra:** o destaque avança por estimativa de tempo (pausas ponderadas, velocidade aprendida **por idioma e por voz**), sem voltar atrás e chegando perto do fim da frase.
5. **Idioma de áudio ≠ idioma do livro:** fala a tradução; sem tradução, cai para o original **e a voz acompanha** o idioma do texto realmente falado.
6. **Pular o que não é fala:** frase sem letra nem número é ignorada; 3 erros seguidos param a narração.
7. **Palavras ouvidas:** só conta quando a frase termina bem (`end`), pelas palavras do texto falado.
8. **Passo (setas):** ← → andam frase a frase atravessando parágrafos; tocando, a voz segue da nova frase; parado, só a marca anda.
9. **Gancho de treino:** depois de cada frase, o modo de treino pode pedir "repetir"; a velocidade pode ser escalada (`rateScale`).
10. **Velocidade 0,1× a 3×** de 0,1 em 0,1 (preferência já no núcleo novo).

---

## 3. Desenho proposto

### 3.1 Peças (arquivos novos em `site/novo/assets/js/narrador/`)

```
              ┌────────────────────────────────────────────────────────┐
  Leitor ───▶ │  narrador.js   laço de reprodução, cursor, token,      │ ──▶ eventos tipados
 (fonte de    │                passo, retomar na palavra, ganchos      │     (marcação, legenda,
  texto)      └──────┬─────────────────┬──────────────────┬────────────┘      teleprompter, registro)
                     │                 │                  │
              ritmo.js (puro)    vozes.js (puro)    voz-*.js (motores)
              tempo por caractere,   escolher a voz,    navegador (speechSynthesis + fila à frente)
              CPS por idioma+voz,    ranking            neural (Piper, opcional)  ·  [gravada, futuro]
              posição estimada
```

| Arquivo | Responsabilidade | DOM? | Testável sem Chrome real? |
|---|---|---|---|
| `ritmo.js` | modelo de tempo: pesos de pausa, tempo acumulado, busca da posição, aprendizado de velocidade por idioma+voz | não | **sim, determinístico** |
| `vozes.js` | `pontuar` e `escolher(idioma, nomePreferido, lista)` | não | **sim** |
| `voz-navegador.js` | `falar(texto, idioma, { velocidade, aoProgresso, proxima }) → Promise<'end'\|'cancel'\|'error'>`, fila à frente, `cancelar()` | não | sim, com **speechSynthesis falsa** |
| `voz-neural.js` | adaptador do Piper (`ingles-voz.js`) atrás do mesmo contrato; devolve `'fallback'` quando não ativo | não | sim, com Piper simulado |
| `narrador.js` | `abrir(fonte)`, `tocar(p, s)`, `parar()`, `passo(dir)`, `retomarNaPalavra()`, `estado()`; ganchos `aoTerminarFrase`, `escalaDeVelocidade`, `modoTreino` | não | sim |

**Contrato da Fonte** (quem fornece o texto; o Leitor implementa): `paragrafos()`, `frases(p)`, `idiomaOriginal`, `texto(p, s, idioma, token) → Promise<{ text, lang } \| null>` (traduz ou cai no original), `jaPronta(p, s, idioma) → { text, lang } \| null` (para a fila à frente, sem esperar).
**Contrato da Voz**: `ativa(idioma)`, `falar(...)`, `cancelar()`, `filaAFrente()`. O Narrador não sabe qual motor está usando.

### 3.2 Eventos (tipados, declarados no núcleo)
`narracao-estado { tocando }` · `narracao-frase { p, s, texto, idioma }` · `narracao-palavra { ci, len, texto, idioma }` · `narracao-parou` · `narracao-retomou` e o já existente `frase-ouvida { palavras, p, s }` (o registro de estudo já escuta). Mapa dos eventos de hoje: `sentence`→`narracao-frase`, `piece`→(mesmo evento, com o texto falado), `wordpos`→`narracao-palavra`, `heard`→`frase-ouvida`, `playstate`→`narracao-estado`, `stop`→`narracao-parou`, `restartspeech`→`narracao-retomou`.

### 3.3 O que NÃO entra no Narrador
- **Marcação na tela** (`wrapWords`, `setWordAt`, faixa de linha, rolagem): é do **Leitor** (segunda metade da R2), que escuta `narracao-frase` e `narracao-palavra`.
- **Alinhamento de palavras entre idiomas** (`mapPos`): serviço do Leitor/Narrador consumido pela marcação (área `AL`).
- **Gravação da voz do aluno** (shadowing): atividade da **R4**.
- **Tradução**: serviço Tradutor, atrás da Fonte.

### 3.4 Melhorias possíveis (NÃO nesta fase; só depois da paridade, uma por vez)
- **Guardar a velocidade média aprendida por voz** (hoje volta ao valor típico a cada abertura da página): melhora a sincronia já na primeira frase. **Decidido: só depois da paridade.**
- Estado da narração concentrado num só objeto, em vez de variável global mexida por várias funções (já resolvido pela arquitetura acima).
- Relógio injetável (`agora()` e timers), usado para testar sincronia de forma **determinística** (ver 4).

---

## 4. Como vamos provar que nada mudou (estratégia de testes)

Novo arquivo `site/tools/test_novo_narrador.ps1`, no mesmo estilo. Três camadas:

1. **Ritmo, determinístico (sem Chrome de fala, sem relógio real).** Os 4 cenários do `test_sync.ps1` do livro: voz **lenta**, **rápida**, **esparsa** (evento de palavra só a cada 3) e **com evento em toda palavra**; mede o erro médio em palavras entre o destaque e a palavra realmente falada, critério herdado: **erro médio ≤ 1,5 palavra**. Como o tempo é simulado, **não sofre da instabilidade por carga da máquina** que vimos nos testes de hoje.
2. **Comportamentos 1–10 da seção 2, com `speechSynthesis` falsa controlada à mão:** fila à frente sem lacuna (Z2), retomar da palavra (Y1 e Y2), troca de idioma no meio (c6), passo e setas (lógica de AR1 e AR4), parada após 3 erros, token cancelando eventos atrasados, contagem de palavras ouvidas, gancho de repetir, escala de velocidade.
3. **Paridade com o app de hoje:** a mesma sequência (abrir, tocar, trocar velocidade, passo, parar) roda no `ingles.js` (moldura, como no teste de dados) e no Narrador; compara-se a **sequência de falas** (texto, idioma, velocidade, ordem). É o mesmo método que provou a mescla idêntica na R1b.

Os testes da área `c5`, `V`, `X`, `Z3–Z5` e `AL4` dependem da **marcação na tela, do teleprompter e da legenda**; passam quando o **Leitor** e os **modos de leitura** existirem (R2 segunda metade e R3). A matriz (`08`) registra isso, item a item.

---

## 5. Sequência de trabalho da R2

| Etapa | Entrega | Saída verificável |
|---|---|---|
| **R2.1** — **FEITA 22/11/2026** | `ritmo.js` e `vozes.js` | cenários de sincronia determinísticos verdes; ranking de voz igual ao de hoje (**13 verificações `NR`, ver seção 7**) |
| **R2.2** — **FEITA 23/11/2026** | `voz-navegador.js` e `narrador.js` com `speechSynthesis` falsa | comportamentos 1–9 verdes (38 verificações no total, ver seção 8) |
| **R2.3** — **FEITA 23/11/2026** | `voz-neural.js` (adaptador do Piper) | com Piper simulado, cai no navegador se falhar (área `G`) |
| **R2.4** — **FEITA 23/11/2026** | Teste de paridade com o `ingles.js` de hoje | sequências de falas idênticas (6 cenários) |
| **R2.5** | **Leitor**: texto, frases, marcação em 4 camadas, importação, tradução por frase | áreas `c2 c4 R W` e as de marcação (`5c–5f`, `V4–V8`) |
| **R2.6** | Integração e atalhos (setas, F11) | `AR`, `Y`, `EX` verdes no app novo |

Cada etapa termina com **testes verdes, documentação atualizada e CHANGELOG**, e só avança com o seu aval.

---

## 6. Decisões do autor (2026-11-22)

1. **Desenho aprovado; começar pela R2.1.**
2. **Velocidade aprendida por voz: guardar, mas SÓ depois da paridade** (melhoria separada e testada; a R2 mantém o comportamento de hoje: reaprender a cada abertura).
3. **Voz neural (Piper): portar o adaptador já na R2.3** (não só o contrato), com teste usando um Piper simulado.
4. **Ordem: Narrador primeiro, Leitor depois.**

---

## 7. R2.1 · resultado (2026-11-22)

**Entregue:** `site/novo/assets/js/narrador/ritmo.js` e `vozes.js` (puros: sem DOM, sem relógio, sem fala) e `site/tools/test_novo_narrador.ps1` (**13 verificações, todas passando**).

| Peça | Prova |
|---|---|
| `ritmo.modelo` (tempo acumulado com pausas da pontuação) | **idêntico** ao código antigo em 300 textos aleatórios (NR1) |
| `ritmo.posicaoEm` (posição estimada por busca binária) | **idêntica** em 600 combinações de texto, velocidade e tempo (NR2) |
| `ritmo.novaTabela().aprender` (velocidade aprendida por idioma e voz, limites 6–40) | **idêntica** em 600 casos; começa em 16 (pt) e 17 (en); uma voz não afeta outra (NR3) |
| `vozes.escolher` e `vozes.ordenar` | **idênticas** à escolha do `ingles.js` e ao menu de vozes da casca em 600 listas aleatórias: o menu e o Narrador sempre concordam na "melhor voz" (NR4, NR5) |
| Sincronia por estimativa (voz sem evento de palavra) | cenários lenta e rápida do `test_sync.ps1` a 0,7×, 1× e 1,5×, **tempo simulado**: erro médio **0,35 a 0,73 palavra** (limite herdado: 1,5); o destaque **nunca volta atrás**; chega a 1 palavra do fim em **todas** as frases (NR6, NR7) |

**Método:** o teste carrega uma **cópia literal do código antigo** ("oráculo") ao lado do módulo novo e compara com entradas aleatórias de semente fixa. Como não usa fala nem relógio reais, **não sofre da instabilidade por carga da máquina** dos testes de hoje.
**Observação honesta:** no pior caso (frase de aprendizado, sem calibração prévia) o erro máximo chegou a 5 palavras com voz lenta; depois da primeira frase o erro cai (p95 = 3). É o comportamento do algoritmo de hoje, preservado de propósito (a calibração guardada entre sessões é a melhoria decidida para depois da paridade).

---

## 8. R2.2 · resultado (2026-11-23)

**Entregue:** `voz-navegador.js` (motor do navegador) e `narrador.js` (laço de reprodução) em `site/novo/assets/js/narrador/`, ligados em `site/novo/index.html`. `test_novo_narrador.ps1`: **38 verificações, todas passando** (13 da R2.1 + 25 novas; na R2.3 sobem para 50).

| Peça | O que se prova (sem fala nem relógio reais) |
|---|---|
| `voz-navegador` | voz e velocidade certas (NV1) · **fila à frente sem lacuna**, desligada nos modos de treino, limpa se o fluxo mudou (NV2) · **vigia de partida**: 1ª vez "restart", repetida "error" (NV3) · estimativa por tempo sem voltar atrás e evento de palavra que manda (NV4) · reinício e cancelamento (NV5) · vigia da voz muda (NV5c) |
| `narrador` | sequência e eventos, palavras ouvidas só em "end" (NA1) · **token** que descarta evento atrasado (NA2) · **retoma da palavra** (NA3) · pula sem letra, para após 4 erros (NA4) · passo parado e tocando (NA5) · idioma do áudio ≠ do livro (NA6) · gancho de repetir (NA7) · tradução tardia após parar (NA8) · sem fonte (NA9) · de ponta a ponta com o motor (NA10) |

**Contratos como implementados:** a Fonte tem `paragrafos()`, `frases(p)` (contagens), `idiomaAudio()`, `texto(p, s, idioma, ativo)`, `jaPronta(p, s, idioma)` e opcionais `primeiraVisivel()`, `antes(p, s, peca)`. A Voz tem `falar`, `cancelar`, `reiniciar`. O Narrador não conhece o motor; a voz neural (R2.3) entra atrás do mesmo contrato.
**Fidelidade:** a parada por erros conta o **total** (como hoje), não "3 seguidos". O relógio (`agora`, timers) e a `speechSynthesis` são injetados, então os testes são determinísticos.
**Falta (R2.4):** comparar a sequência de falas com o `ingles.js` de hoje, lado a lado.

---

## 9. R2.3 e R2.4 · resultado (2026-11-23)

**R2.3, `voz-neural.js`:** `criarNeural({ preferencias, fabrica, Audio, relogio, velocidade, ... })` e `compor({ neural, navegador })`. Provas com **Piper e áudio simulados** (NN1–NN11): só ativa se ligada **e** com modelo baixado; modelo apagado do navegador não é baixado escondido (devolve `fallback` e avisa); falha de síntese, erro de áudio e reprodução bloqueada caem no navegador sem travar; preparar à frente com cache (1 síntese para 3 pedidos); cancelar durante a síntese; reinício que não gruda na frase seguinte; composição com queda no meio do caminho; ponta a ponta com o Narrador. O painel de baixar/ativar/remover fica para a R3 (tela de configuração).
**R2.4, paridade:** o app de hoje (`../ingles.html`) roda numa moldura com o **mesmo motor de fala falso** do Narrador novo. Seis cenários, **todos idênticos**: leitura inteira com fila à frente · parar no meio com eventos de palavra · passo tocando · trocar velocidade no meio (retoma da palavra) · áudio em português com tradução · quatro erros. Compara texto, idioma, velocidade, entrada na fila, frases e palavras ouvidas. Uma verificação de sanidade (PA-sanidade) confirma que cada cenário exercita o que diz.
**Total do teste do Narrador:** 58 verificações.

---

## 10. R2.5 · Leitor, parte 1 (2026-11-23): texto, Tradutor e Fonte

**Entregue (sem DOM, provado contra o app de hoje):** `site/novo/assets/js/leitor/texto.js` (limpeza de PDF/TXT, versos, idioma, frases), `tradutor.js` (serviço Tradutor) e `fonte.js` (a Fonte do Narrador feita de documento + Tradutor). Teste: `site/tools/test_novo_leitor.ps1`, **24 verificações**, que rodam o app de hoje numa moldura e comparam resultado a resultado.

| Peça | Prova |
|---|---|
| `texto` | idêntico ao de hoje em 200 PDFs (linhas), 200 documentos de 1–6 páginas (cabeçalho, rodapé, número de página, hifenização, título, frase partida entre páginas), 12 TXT, 300 textos (idioma e frases); casos legíveis 2a–2g da matriz |
| `tradutor` | 40 parágrafos à frente da âncora, "traduzir tudo", mesmo resultado **e mesmo número de chamadas** que hoje; cache de frase; sem tradutor; falha; a narração espera o parágrafo |
| `fonte` | Narrador + voz do navegador + Tradutor reais falam o **mesmo** que o app de hoje em 3 cenários (idioma do livro, português a partir do começo, português a partir do meio) |

**Contrato da Fonte, como implementado:** `doDocumento({ doc, tradutor, idiomaAudio, aoOcupado, primeiraVisivel })`.
**Falta da R2.5:** marcação na tela em 4 camadas, posição estável quando o layout muda, setas palavra a palavra, alinhamento entre idiomas, e a tela do Leitor (a importação por arquivo pela interface é da Estante, R3).

---

## 11. R2.5 · Leitor, parte 2 (2026-11-23): página, marcação, alinhamento e setas

**Decisão do autor:** proposta visual aprovada com a opção A nas três escolhas (ver `07`, seção 11): notas em folha que sobe (margem em tela larga), retorno da escrita por regras na hora, gravar-se opcional e local.
**Entregue, provado contra o app de hoje (`test_novo_leitor.ps1`, 41 verificações):**

| Módulo | Prova |
|---|---|
| `pagina.js` | HTML **igual** ao de hoje: texto corrido, estrofe, lado a lado, tradução frase a frase, repintura com frase marcada, documento de 650 parágrafos pintado em partes |
| `marcacao.js` | quatro camadas ligadas aos eventos do Narrador; HTML **igual** a cada passo (frase, palavra, mudar de parágrafo, parar); faixa de linha visível tocando e escondida ao parar; tela em português com voz em inglês |
| `alinhar.js` | `mapPos` **idêntico** em 400 pares aleatórios; AL1 e AL2 (adjetivo e substantivo trocados); preparar palavras com cache compartilhado |
| `explorar.js` | setas palavra a palavra: **igual** a hoje em 41 passos nos modos inglês, português e lado a lado; termina quando a narração toca |

**Contrato do Leitor, como implementado:** `pagina.criar({ host, doc, lerIdioma, lado, aoPintar })`, `marcacao.criar({ pagina, faixa, envoltorio, modo, mapear }).ligar(eventos)`, `explorar.criar({ host, envoltorio, doc, lerIdioma, pagina, marcacao, narrador, tradutor, alinhar, eventos })`. O Narrador ganhou `posicionar(p, s)`.
**Falta da R2.5:** posição estável quando o layout muda (`R1–R6`), a tela que junta tudo, e as telas de Comentar, Escrever e Minhas notas.

---

## 12. R2.5 · Leitor, parte 3 (2026-11-23): posição estável e a tela `#/ler/<livro>`

**`posicao.js`:** enquanto o texto reflui, nenhuma posição é gravada; quando a altura assenta, volta ao parágrafo certo. Prova (R1–R5), com o app de hoje e o novo lado a lado: rolar até o parágrafo 60, estreitar a largura (900 para 420 px), trocar de modo e voltar, alargar: a posição continua 60 e nenhuma posição errada é gravada; depois a rolagem volta a gravar normalmente.
**`tela-leitor.js`:** a tela de verdade. Abre o livro do banco do app de hoje, pinta, narra com marcação, traduz por frase, explora com as setas, grava a posição e as palavras ouvidas, liga o registro de estudo. Verificada de ponta a ponta no app novo (T1–T10).
**Total do teste do Leitor:** 55 verificações (duas rodadas seguidas verdes).
**Falta:** ~~Comentar~~ (feito, seção 13), Escrever e Minhas notas (decisões em `07`, seção 11); a Estante (R3) para abrir livros pela interface.

---

## 13. R2.5 · Leitor, parte 4 (2026-12-01): a folha "Comentar o trecho"

**Módulos:** `regras.js` (retorno por regras, função pura), `notas.js` (notas do aluno no `kv` do banco novo, só no aparelho; falha de gravação rejeita e não deixa nota "só na tela"), `folha.js` (as três abas Nota, Comentar e Contexto). Ligados em `tela-leitor.js`; o ponto ● na margem marca as frases com algo guardado.
**Layout (uma só estrutura, o CSS escolhe):** celular em pé = folha fixa de baixo (até 62% da altura, acima do menu, respeita a área segura); a partir de 900 px = coluna de 340 px ao lado do texto; a partir de 1600 px = letra e alvos maiores. Sem cor como único sinal; alvos de 44 px; Esc, setas, Tab e toque funcionam.
**Prova:** `test_novo_leitor.ps1` = **83 verificações** (RG1–RG5, NT1–NT6, F1–F17); F14 confere o layout em 1200 px e F17 numa janela de 420 px (largura útil, sem rolagem lateral, botões de 44 px). Conferido por mutação.
**Contrato:** `folha.criar({ host, notas, regras, contexto, pergunta, aoMudar })`; `contexto({p,s,frase})` devolve `{ texto, fonte }` ou nulo (hoje sempre nulo: falta o catálogo `notas.json`, `07` seção 4.6); `pergunta(...)` devolve o enunciado do catálogo (hoje vazio: comentário livre).
**Falta:** gravar a própria voz (opcional e local), Escrever, Minhas notas, o catálogo de contexto e perguntas, e a prova em aparelho real (Kindle, TV, Safari).

> **Registro da outra sessão (mesma data), mantido para histórico.** Outra sessão implementou a R2.2 em paralelo e mesclou em `main` antes desta. Na mescla ficou a implementação desta sessão (`voz-navegador.js` e `narrador.js`, com 38+ verificações, voz neural, paridade com o app de hoje e o Leitor por cima); os contratos de Fonte e de Voz coincidem. As verificações NR8–NR25 daquela sessão deixaram de existir como arquivo; os comportamentos que elas cobriam estão nas verificações NV e NA deste teste.

**Entregue:** `site/novo/assets/js/narrador/voz-navegador.js` (motor de voz do navegador) e `narrador.js` (laço de reprodução), ligados em `site/novo/index.html`; `test_novo_narrador.ps1` foi de 13 para **25 verificações** (NR8a e NR8–NR17). O app de hoje não foi tocado.

**Método:** nada de fala nem relógio reais. Os testes usam uma `speechSynthesis` **falsa** (nada começa nem termina sozinho; o cancelamento chega depois, como no navegador) e um **relógio falso** injetado (`agora`, `setInterval`, `setTimeout`). Por isso não sofrem com a carga da máquina. Confirmei que os testes pegam defeito: desligar a limpeza da fila (NR9) ou o cancelamento por token (NR8) faz o teste correspondente falhar.

| Comportamento (seção 2) | Prova |
|---|---|
| 1 · cancelamento por token | NR8: depois de parar e de começar outra frase, eventos atrasados (palavra, fim) da fala velha são ignorados |
| 2 · fila à frente sem lacuna | NR9: cada frase é enviada uma vez, na ordem; nos modos de treino não há fila; pulo ou velocidade diferente limpam a fila que sobrou |
| 3 · retomar da palavra | NR10: trocar a velocidade fala "delta epsilon…" a 2× e o destaque nunca volta atrás |
| 4 · sem evento de palavra | NR11a: destaque por estimativa cresce sem voltar e chega ao fim; NR11b: com evento em dia a estimativa não corre à frente |
| 5 · idioma do áudio ≠ do livro | NR12: fala a tradução com a voz pt-BR; sem tradução cai no original e a voz acompanha (en-US) |
| 6 · pular o que não é fala; erros | NR13: frase sem letra é pulada; mais de 3 erros seguidos param |
| 7 · palavras ouvidas | NR14: só conta no `end`, pelas palavras do texto falado |
| 8 · passo (setas) | NR15: parado só a marca anda (atravessa parágrafos, para nas pontas); tocando a voz segue |
| 9 · ganchos de treino | NR16: "repetir" fala de novo; escala de velocidade multiplica (1,2 × 0,5 = 0,6) |
| 10 · velocidade 0,1×–3× | NR16: 0,1 e 3 chegam à voz sem corte |
| vigias (mapa da seção 1) | NR17: vigia de partida (7 s, tenta de novo uma vez) e de mudez |

**Contratos fixados (para o Leitor da R2.5 e a voz neural da R2.3):** Fonte `{ paragrafos, frases, texto(p,s,idioma,vale), jaPronta, antecipar?, primeiraVisivel? }`; Voz `{ falar, cancelar, pedirReinicio, limparReinicio }`; eventos `narracao-estado`, `narracao-frase`, `narracao-palavra`, `narracao-parou`, `narracao-retomou` e `frase-ouvida { palavras, p, s }`. Diferença deliberada em relação ao texto da seção 3: a Fonte recebe `vale()` (função) no lugar do `token` numérico, para não expor o contador interno.
**Adiado de propósito:** a marcação na tela (Leitor, R2.5), o adaptador do Piper (R2.3) e a prova de paridade com o `ingles.js` de hoje (R2.4).

---

## 13. Registro da outra sessão: R2.3 (mesclada em `main` antes desta; substituída na mescla)

> Outra sessão fez a R2.3 em paralelo (`voz-neural.js` e `voz.js`, commit `dd67cd1`). Na mescla ficou a implementação desta sessão (`voz-neural.js` com `criarNeural` e `compor`, provada nas verificações NN e usada pela tela do Leitor); `voz.js` saiu da árvore e continua no histórico do Git. O texto abaixo é o registro daquela sessão, mantido para histórico.

**Entregue:** `voz-neural.js` (motor do Piper atrás do contrato de Voz) e `voz.js` (compõe neural + navegador), ligados em `site/novo/index.html`; `narrador.js` ganhou o pedido opcional `voz.preparar` (sintetiza as 2 frases seguintes). `test_novo_narrador.ps1`: 25 → **35 verificações** (NR18a, NR18–NR25), com Piper, áudio e relógio **falsos** (não baixa nada, não toca nada).

**Port, não reescrita:** `voz-neural.js` é o motor de `ingles-voz.js` (linhas 56–123): fila única de síntese, cache de 30 frases (as mais antigas liberam o áudio), posição do texto pela fração do áudio sobre o texto ponderado (mesma conta do `ritmo.js`), falha → `'fallback'` e idioma desligado na sessão. **Fica de fora de propósito:** o painel de ativar/baixar a voz, a confirmação do download (~60 MB) e as preferências no `localStorage` — são tela e vêm com as telas; este módulo recebe as `prefs` por injeção.

| Prova | O que garante |
|---|---|
| NR18 | a neural só vale com a opção ligada, o modelo baixado e suporte do aparelho, **por idioma** |
| NR19 | áudio na velocidade pedida; posição = fração tocada sobre o texto ponderado; fim devolve `end` |
| NR20 | uma síntese por vez, cache, sem letra não sintetiza, mais de 30 frases liberam as antigas |
| NR21 | cancelar na síntese ou no áudio devolve `cancel`; "fim" atrasado não muda nada |
| NR22 | síntese com erro, erro de áudio, `play` bloqueado e modelo apagado → `fallback` (aviso à tela; modelo ausente marcado como não baixado) |
| NR23 | a biblioteca (~60 MB) só carrega quando vai falar, uma vez, um modelo por voz |
| NR24 | voz composta: neural, queda para o navegador com o mesmo texto, direto ao navegador; "recomeçar" vale para os dois e não fica preso |
| NR25 | no Narrador, a frase de agora entra na fila de síntese antes das seguintes; trocar a velocidade com a neural retoma da palavra |

**Diferença deliberada (única):** no app de hoje o aviso `sentence` dispara a síntese das próximas frases **antes** de a frase atual ser pedida, então a frase de agora esperava atrás das seguintes na fila (a primeira frase demorava mais). No Narrador novo a frase atual é pedida primeiro (NR25). Não muda o que é falado nem a ordem das falas (a prova de paridade da R2.4 compara falas, não a ordem interna da síntese).
**Ainda não provado (R2.4):** que o motor real (`piper-tts-web.js`) funciona ligado a este adaptador; o teste usa um Piper simulado, como o desenho prevê.

---

## 14. Leitura limpa e bateria de aparelhos (2026-12-02)

**Leitura limpa** (`leitor/limpo.js` no app novo; `ingles-limpo.js` no app de hoje): nos aparelhos **sem mouse** (celular, tablet, e-reader, TV), durante a narração, os painéis saem da tela e ficam o texto, a marcação e a narração; o **toque** traz os controles de volta (e **não** pula a narração: o clique é engolido na captura). 3,5 s sem tocar para sumir; 4,5 s depois do último toque para sumir de novo; parada a narração, tudo fica à vista; qualquer tecla também traz de volta. Preferência `dd-ingles-limpo`: `auto` (padrão), `on`, `off`. No computador (hover + ponteiro fino) nada muda. O teleprompter, que já é tela limpa, fica de fora.
**Bateria de aparelhos** (`site/tools/test_dispositivos.ps1`): 7 perfis (celular em pé e pequeno, celular deitado, tablet, computador, TV, e-reader sem voz/tradutor/`matchMedia`) × os dois apps, 139 verificações. Pegou rolagem lateral real da barra de estudo do app de hoje a 360 px (corrigida em `ingles.css`). É simulação no Chrome sem tela, **não** substitui aparelho real.
**Tradução no celular:** o Tradutor do Chrome de computador (138+) não existe no navegador do celular; backup e nuvem não levam as traduções (nem o texto dos livros). Fica pendente a decisão do autor entre traduções prontas no catálogo, serviço online opcional ou pacote de traduções exportado do computador (ver CHANGELOG de 2026-12-02).

---

## 15. Narração sem paradas e painéis recolhidos em todos os aparelhos (2026-12-02)

**Medir primeiro:** `site/tools/test_fluidez.ps1` (114 verificações) roda o app de hoje com um motor de voz falso que imita o do Chrome (partida a frio, fila, e o defeito de **engolir a fala pedida logo depois de `cancel()`**) em 4 perfis de tradutor/voz × 4 combinações de Ler/Ouvir × texto e teleprompter, e mede parada entre frases (até 120 ms), adiantamento da tela sobre o áudio (até 60 ms), sincronia da linha do teleprompter, ordem das frases e saltos.
**O que foi corrigido:** (1) `cancelSpeech`/`speakSafe`: toda fala espera 90 ms depois do último cancelamento e o vigia de partida cai de 7 s para 2,5 s (a causa mais provável das travadas a cada toque, seta ou troca de velocidade: antes, mais de 15 s de silêncio no motor falso); (2) a fila antecipada é tentada a cada ciclo de 60 ms; (3) tradução das próximas frases em paralelo e `sentenceTr` (tradução por frase visível para fila, teleprompter e legenda); (4) buffer de partida (até 4 s, 3 frases). O motor de voz do app novo recebeu (1) e a fila a cada ciclo.
**Leitura limpa:** em todos os aparelhos, durante a narração e em qualquer combinação de Ler/Ouvir, os painéis (no teleprompter: barra de cima, painel de baixo e progresso; na legenda: os botões; no texto: barra de estudo, Voltar, status; no site pai: cabeçalho, rodapé e menu) se recolhem depois de 3,5 s sem gesto e **voltam ao mexer o mouse (4 px ou mais, nunca o "mover" de mentira do navegador), tocar ou apertar uma tecla**; o primeiro toque só revela; no teleprompter e na legenda os painéis só ficam transparentes (a linha não muda de lugar). Preferência `dd-ingles-limpo`: Ligada (padrão) ou Desligada.
**Limite:** o relógio do teste é virtual, então a medida é da espera lógica, não do custo de CPU nem das vozes reais. Próximo passo se ainda houver paradas: registrar no app o intervalo real entre frases e a espera por tradução.
