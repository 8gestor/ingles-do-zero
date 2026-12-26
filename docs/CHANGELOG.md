# Registro de evolução (CHANGELOG)

> Uma entrada por dia de trabalho, da mais nova para a mais antiga. Escreva **o que mudou, por quê e como conferir**. Mantém o autor e o Claude sem precisar reler conversas antigas.
## 2026-12-26 · Menu simplificado

- Pedido do autor: menu lateral só com Biblioteca e Manual. Saíram do menu Leitor/Subir PDF, Progresso, Vocabulário e Configurações. Código e dados continuam; para voltar, uma linha em `sumario.js`.

## 2026-12-26 · Texto em formato de livro

- Pedido do autor: ler como num livro. Parágrafos com recuo na primeira linha e sem espaço entre eles, capítulos centralizados, texto justificado com hifenização no idioma do texto.
- O padrão passa a ser justificado; quem já tinha preferências é justificado uma vez e pode voltar a "Esquerda" no painel Aa. Versos, "lado a lado" e teleprompter não mudam.

## 2026-12-25 · Página corrida não volta mais durante a narração

- Relato do autor: o texto ficava voltando atrás. Causa: a leitura limpa esconde e mostra os painéis; a moldura muda de largura e o núcleo "restaurava" o começo do parágrafo; a barra de estudo também encolhia e empurrava o texto.
- `DDLab.segurarTela`: nesses momentos a frase falada fica no mesmo ponto da tela. Medido no Chrome em servidor local: diferença de até 1 px em 7 trocas.

## 2026-12-25 · Narração gravada da Primeira Noite (publicado)

- Pedido do autor (narração o mais próximo do humano). A Primeira Noite de "Noites Brancas" foi gravada de antemão com voz sintética de IA (Kokoro-82M, Apache 2.0): Dora em português, Michael em inglês. Autor ouviu o piloto e aprovou.
- 550 MP3 (um por frase, mono 64 kbps, 20 MB) e `indice.json` em `site/assets/audio/noites-brancas/`; módulo `ingles-gravado.js`. Só o arquivo da frase falada é baixado.
- A frase é achada pelo texto exato; fora da gravação (ou com outra tradução) segue a voz de sempre. Nesse trecho vale no lugar das vozes por personagem (as cores continuam). Liga/desliga em Configurações.
- Conferido no Chrome em servidor local: 275 de 275 frases com gravação em PT e EN, leitura contínua, teleprompter, troca de velocidade, parar, passagem para a Segunda Noite. Baterias com "tudo certo".
- Gerado fora do repositório (`amostra-voz\app`: `piloto.mjs`, `fatiar.mjs`, `para-mp3.ps1`, este com o conversor do próprio Windows).

## 2026-12-25 · Teleprompter: palavra marcada mais perto do traço (publicado)

- Medido no Chrome do autor (1920 px): centro da palavra marcada em média 63 px à direita do traço (10%: -45; 90%: +177); sobre o traço em 60% do tempo.
- Durante o deslize a esteira mira 70% do caminho até a próxima palavra (antes 50%). Parada ou explorando com as setas, como antes. Teste Z1 ajustado de propósito.
- Espera até a voz começar, medida após publicar as partes: 8,6 s (PT) e 3,1 s (EN), antes 29 s e 17 s.

## 2026-12-25 · Voz neural começa pela primeira parte (publicado)

- Depois de publicar as partes, a primeira geração no Chrome do autor esperou 29 s e 17 s (causa não confirmada). Com o modelo carregado: partes 2,5 + 3,1 + 2,0 s.
- Agora cada parte toca assim que fica pronta, com a pausa entre elas, e a frase atual entra na fila antes das seguintes. Baterias com "tudo certo"; falta medir no navegador.
- Alinhamento do teleprompter: o ajuste 1,12× **não melhorou de forma clara** (centro da palavra em 64–70% da tela; traço em 62%).

## 2026-12-25 · Voz neural: frases longas em partes (publicado)

- Frases acima de 120 caracteres são geradas em partes, cortadas na pontuação, e juntadas com pausas (vírgula 0,25 s; ; 0,5 s; ponto 0,6 s). Sem esticar o áudio. A marcação se apoia no início e no fim de cada parte.
- Teleprompter: deslize por palavra de 1,35× para 1,12× a duração, para a palavra marcada ficar mais perto do traço.
- Branch `fix/narracao-partes`. Publicado com autorização do autor.

## 2026-12-25 · Desfeito o ajuste de ritmo da voz neural

- **Motivo (autor):** voz robotizada e o inglês "parece bêbado". O áudio era reproduzido a 0,5–0,7×, e a voz Ryan comprime frases acima de ~150 caracteres. O site voltou ao comportamento anterior (a entrada abaixo fica como registro).

## 2026-12-25 · Ritmo da narração com voz neural (app de hoje)

- **Relato do autor:** narração rápida demais, sobretudo em textos maiores. Medido no Chrome do autor a 1× (palavras/min): Ryan 244–260, Lessac 180–233, Faber 158–189.
- **Mudança:** com a voz neural, 1× passa a ser cerca de **130 palavras/min** para qualquer voz e tamanho de frase. Parte na geração (`ddStretch` sobre `length_scale`, linha marcada `dd:` em `piper-tts-web.js`), o resto na reprodução, medindo cada áudio (`ingles-voz.js`, `fator`).
- **Menus de velocidade (casca e legenda):** quatro níveis no topo (Devagar 0,85× ≈110, Estudo 1× ≈130, Natural 1,2× ≈155, Rápido 1,4× ≈180) e o ajuste fino de 0,1× a 3× mantido. A voz do navegador e o app novo (`/novo/`) não mudaram.
- **Conferir:** baterias do app de hoje, fluidez, sincronia, personagens e dispositivos com "tudo certo". **Falta ouvir com a voz real** e medir o tempo de geração (tende a aumentar).

## 2026-12-24 · Teleprompter: a esteira volta a deslizar; voz neural fora do processo da tela

- **Pedido do autor:** "ainda apresenta muito defeito"; travamento da esteira e sincronia.
- **Causas medidas no Chrome do autor:** o tema Papel anulava todas as transições, então a esteira saltava de palavra em palavra; a voz neural (Piper), ligada no navegador dele, gerava o áudio na própria página (congelamentos de até 2,3 s); avisos de palavra quase simultâneos inflavam o ritmo estimado.
- **Correções:** exceção da esteira no tema Papel; `ingles-voz-worker.js` (com volta ao modo antigo se o worker falhar); ritmo com limites realistas.
- **Medido (28 s, voz do navegador, servidor local):** esteira parada 26,4 s em 44 paradas antes, 7 s em 10 depois.
- **Pausa entre frases:** o app já enfileira a frase seguinte; a demora restante (0,08 a 0,28 s além da pausa natural da voz) é do motor de voz. Sem mudança no código.
- **Limites:** a voz neural não informa a palavra: marcação estimada, e as vozes por personagem não valem com ela ligada.

## 2026-12-24 · Página inicial enxuta e página de Noites Brancas

- **Pedido do autor:** "a página inicial está muito poluída"; uma página por livro, começando por Noites Brancas.
- **O quê:** `ingles-livro.js`: cartão do livro no início; estante, plano semanal e textos em blocos fechados (nada removido); página com "antes de começar" e 5 sessões. Texto preparado com apoio de IA, **falta a revisão do autor**.
- **Como conferir:** `test_ingles_modulos.ps1` (LN1 a LN4). `test_dispositivos.ps1` agora abre o bloco antes de conferir a estante.
- **Falta:** notas no texto, resumo e perguntas por sessão; vozes dos personagens só na sessão 1.

## 2026-12-24 · Piloto: vozes e cores por personagem (Noites Brancas, Primeira Noite)

- **Pedido do autor:** vozes e cores diferentes para cada personagem no diálogo.
- **O quê:** `ingles-personagens.js`: narração e Sonhador com a mesma voz (tom um pouco diferente nas falas), a moça com outra; cor e nome por parágrafo; botão liga/desliga. Quem fala foi marcado com apoio de IA e **falta a revisão do autor**.
- **Como conferir:** `pwsh tools\test_personagens.ps1`.
- **Limites:** só a Primeira Noite; a cor vale para o parágrafo inteiro; voz neural local ignora os personagens; vozes reais não ouvidas.

## 2026-12-24 · Seletor de voz com amostra; painel não fica mais na frente do teleprompter

- **Pedido do autor:** um seletor de voz para ver qual se adapta ao seu jeito de aprender; corrigir o seletor ficando na frente do teleprompter.
- **O quê:** botão ▶ por idioma, aviso se a voz marca palavra a palavra, etiqueta na lista; o painel fecha quando o teleprompter entra e trocar uma opção não traz a casca de volta.
- **Como conferir:** `test_ingles_modulos.ps1` (VZ1 a VZ3).
- **Limites:** testado com vozes simuladas; aparelho real não testado.

## 2026-12-24 · Teleprompter: a linha de baixo marca a palavra falada

- **Pedido do autor:** "sincronize no mesmo nível o teleprompter".
- **Causa:** lendo num idioma e ouvindo no outro, a linha de baixo (idioma falado) convertia a palavra para o idioma de cima e de volta, e podia acender outra.
- **Correção:** marca direto a palavra informada pela voz; par com ordem invertida continua junto.
- **Como conferir:** `pwsh tools\test_sincronia.ps1`.
- **Limites:** a linha grande em outro idioma continua aproximada; no Chrome do autor, a voz Microsoft Maria informa as palavras e as vozes Google testadas não.

## 2026-12-24 · A marcação da palavra não volta mais

- **Pedido do autor:** "o acompanhamento de narração e palavras escritas pula palavras pra trás nas transições"; sincronia sem nenhum gap.
- **Causa:** em cada pausa da voz, o cronômetro de reserva avançava a marcação uma palavra, e o aviso seguinte da voz a puxava de volta.
- **Correção:** com voz que informa a palavra, a estimativa só entra se o aviso sumir por 1,5 s; a posição nunca recua dentro da frase (texto normal e teleprompter, também na leitura em outro idioma).
- **Como conferir:** `pwsh tools\test_sincronia.ps1` (20 verificações; antes da correção, 8 falhavam).
- **Limites:** voz que não informa a palavra continua por estimativa e pode adiantar ou atrasar; testado só com motor de voz falso, não com as vozes reais.

## 2026-12-24 · Projeto organizado em MCP, skills e agents

- **Pedido do autor:** "organize esse projeto em níveis de mcp, skills e agents".
- **O quê:** `.mcp.json` (Supabase somente leitura), skills `testar`, `publicar` e `registrar`, agents `testador`, `revisor-paridade` e `revisor-aparelhos`, e o guia `docs/12-claude-niveis.md`. Nada em `site/` mudou. `CLAUDE.md` e `README.md` atualizados: repositório público e site publicado.
- **Como conferir:** abrir o Claude Code na pasta, digitar `/testar` e olhar `/mcp` e `/agents`. O login do Supabase ainda não foi feito.

## 2026-12-02 · Teleprompter e leitura sem paradas, e painéis recolhidos em todos os aparelhos

- **Pedido do autor:** "enfatize o trabalho no teleprompter, quero que ele nunca trave e nem tenha gap entre o que ouço e o que leio, tem ocorrido com frequência; no momento da leitura os painéis superiores e inferiores se recolham e só retornem quando eu tocar a tela ou mexer o mouse, independente da configuração de escuta e leitura; se preciso, trabalhe com buffer antecipando o carregamento; mantenha essa lógica em todas as outras formas de leitura, mas dê ênfase ao teleprompter."
- **Medir antes de mexer (`site/tools/test_fluidez.ps1`, 114 verificações):** motor de voz falso que se comporta como o do Chrome (a 1ª fala depois de ocioso demora a sair; a que já estava na fila sai na hora; e a fala pedida logo depois de `cancel()` é **engolida**, defeito conhecido), com 4 perfis (tradutor rápido, tradutor lento 0,9 s, voz de rede com partida a frio de 0,9 s, tradutor muito lento 2,5 s) × 4 combinações de Ler/Ouvir × texto normal e teleprompter. Mede a **parada** entre frases (meta: até 120 ms), o **adiantamento** da tela sobre o áudio (até 60 ms), a **sincronia** (a linha do teleprompter mostra a frase que está sendo falada em todas as palavras), as frases faladas na ordem sem repetir, e **saltos** (toque, seta, troca de velocidade; meta: voltar a falar em até partida a frio + 250 ms).
- **Causa mais provável das travadas: a fala engolida depois do cancelamento.** No defeito do Chrome, toda fala pedida colada num `cancel()` some sem aviso; o app repetia o pedido sempre colado no cancelamento e o vigia de partida só percebia depois de **7 s**. Reproduzido no motor falso: **cada toque, seta ou troca de velocidade deixava a narração muda por mais de 15 s** (23 falas engolidas). **Correção:** `cancelSpeech`/`speakSafe` em `ingles.js` (toda fala espera 90 ms depois do último cancelamento; não cancela nem espera se nada toca nem está na fila) e o vigia de partida cai de 7 s para 2,5 s. Depois: cada salto volta a falar em 440 ms (350 de partida da voz + 90 de segurança), nenhuma fala engolida.
- **Buffer antecipado (pedido):** (1) a **fila antecipada** (a frase seguinte entra na fila do motor enquanto a atual toca, sem lacuna) era tentada **uma vez**, na partida; agora é tentada a cada ciclo de 60 ms, então uma tradução que chega no meio da fala entra na fila na hora (com tradutor muito lento as paradas de 350 ms caíram de 9 para 0); (2) **tradução à frente**: as próximas 4 frases (5 na partida) são pedidas em paralelo (`prefetchSentences`), quando a escuta OU a leitura está em outro idioma; (3) **tradução por frase visível**: `sentenceTr` expõe o resultado por frase (antes só o do parágrafo inteiro aparecia), usado pela fila antecipada, pelo teleprompter e pela legenda, de modo que texto e áudio usam a mesma fonte; (4) **buffer de partida**: ao começar ou saltar, espera até 4 s pela tradução das 3 primeiras frases, em paralelo, antes de falar (com o tradutor real, de cerca de 150 ms, é imperceptível).
- **Painéis recolhidos em todos os aparelhos** (`ingles-limpo.js`, app de hoje; `leitor/limpo.js`, app novo): a leitura limpa deixou de ser só de aparelho sem mouse. Durante a narração, em qualquer modo e qualquer combinação de Ler/Ouvir, 3,5 s sem gesto recolhem os painéis (barra de estudo, Voltar, status e aviso; **no teleprompter a barra de cima, o painel de baixo e a barra de progresso; na legenda os botões**; o cabeçalho, o rodapé e o menu do site pai) e o ponteiro do mouse some. Voltam ao **mexer o mouse** (só movimento de 4 px ou mais: o navegador dispara "mover" de mentira quando o layout muda sob o ponteiro parado, e isso faria os painéis piscarem), ao **tocar** ou ao apertar uma tecla. O primeiro toque só revela (o clique é engolido); com o mouse o clique segue normal. No teleprompter e na legenda os painéis só ficam **transparentes** (sem mexer no layout), então a linha corrida não muda de lugar. Parada a narração, tudo fica à vista. Botão em Configurações (app de hoje) e na tela Dados (app novo): **Ligada** (padrão) e **Desligada**; o valor antigo "on" vale como ligada.
- **App novo:** o motor de voz (`voz-navegador.js`) recebeu a mesma espera de segurança depois do cancelamento, o vigia de 2,5 s e a fila antecipada a cada ciclo (opção `seguroMs` só para os testes com relógio falso); a paridade com o app de hoje continua exata. **Ainda não portados para o app novo:** o buffer de tradução por frase e o buffer de partida (o app novo não tem o teleprompter).
- **Testes:** `test_ingles_modulos.ps1` 279 → **283** (LP1 a LP9 reescritos para a regra nova: mouse revela, movimento mínimo não revela, clique do mouse não é engolido, as 4 combinações de Ler/Ouvir, legenda, teleprompter com a linha parada no lugar); `test_novo_leitor.ps1` 97 → **100**; `test_novo_narrador.ps1` mais NV9, NV9b e NV9c; `test_fluidez.ps1` novo (114). **Conferido por mutação:** sem a espera de segurança (58 falhas), sem a fila a cada ciclo (8), sem o buffer de partida (1), teleprompter sem a tradução por frase (2) e mouse sem o limite de 4 px (LP3c). Todas as suítes e a bateria de aparelhos passam.
- **Limites (sem aparelho real):** o relógio do teste é o virtual do Chrome sem tela, então mede a espera **lógica** do fluxo (fila, tradução, ordem dos eventos), **não o custo de CPU** nem o comportamento exato das vozes reais do seu computador. Se ainda houver paradas, o próximo passo é registrar no próprio app o intervalo real entre frases e o tempo de espera por tradução (instrumentação), para ver onde está a parada no seu aparelho.

## 2026-12-02 · Estante com livre acesso: "Ler agora" em todos os livros, a qualquer hora

- **Pedido do autor:** "mostre a estante com livre acesso aos livros pra eu ler qual eu quiser no momento em que eu quiser."
- **Antes:** com um plano de 7 dias em andamento a estante não oferecia botão nos outros 8 livros, e sem plano o botão principal era "Começar a semana". **Agora:** cada um dos 9 livros tem o botão **Ler agora** (principal), sempre disponível, com ou sem plano: abre o livro na hora (na primeira vez o livro entra na biblioteca, já com a tradução pronta do catálogo no lugar da automática) e **não mexe no plano em andamento**. **Começar esta semana** (e **Reler**, nos concluídos) ficam como botão à parte e opcional, só quando não há outro plano. O texto da estante e o manual (português e inglês) dizem isso.
- **Testes:** `test_ingles_modulos.ps1` 277 → **279** (LA1: com o plano do Epicteto em andamento, "Ler agora" abre Noites Brancas e o plano continua; LA2: sem plano, "Ler agora" abre Platão sem criar plano e com a tradução do catálogo); L9, L11 e L13 passaram a contar os dois botões por livro. Bateria de aparelhos **H12**: nos 7 perfis a estante cabe na largura, com os 18 botões à vista e sem rolagem lateral (menor botão: 44 px). Conferido por mutação (esconder "Ler agora" durante o plano derruba o L11 e o LA1).

## 2026-12-02 · As nove traduções do catálogo estão prontas (e uma correção do meu diagnóstico)

- **Feito:** os 9 livros do roteiro têm `assets/livros/<chave>.pt.json`, gerados pelo Chrome do autor (Tradutor en→pt) e exportados pelo botão do próprio site: Noites Brancas (378 parágrafos, 1.373 frases), Emerson (55/528), Epicteto (124/377), Platão (76/428), Sêneca Brevidade (46/348), Sêneca Paz de Espírito (44/417), Stevenson (351/1.391), Thoreau (53/378) e Tolstói (237/1.120). Nenhuma frase vazia; todos com a origem "Tradução automática do Chrome (computador), ainda não revisada pelo autor". A bandeira "tradução pronta" dos 9 está ligada na estante.
- **Teste:** o CT7 confere **os 9 arquivos** contra o texto de cada livro (mesmo número de parágrafos e de frases, chave certa, origem declarada); o ES2 confere as 9 bandeiras; o ES3 foi ajustado (agora todos os livros têm tradução pronta). Todas as suítes e a bateria de aparelhos passam.
- **Qualidade (uma frase do meio de cada livro lida):** tradução de máquina aceitável, com estranhezas ocasionais (ex.: Emerson, "por tudo o que dizemos é a lembrança…"). **Falta a revisão do autor (Q8)**, livro por livro; a declaração continua na tela até lá.
- **Correção do meu diagnóstico anterior (entrada de baixo):** eu escrevi que o Chrome do autor bloqueava os downloads depois do primeiro. **Estava errado.** Os downloads sempre funcionaram: o Chrome dele salva em `OneDrive\Desktop\ESCRITORIO`, e não em `Downloads`, onde eu procurava (os `.tmp` de lá eram outra coisa). O autor chegou a mudar a permissão de downloads automáticos do site a meu pedido, sem necessidade. Lição: conferir a pasta de downloads configurada antes de concluir que um download foi bloqueado.
- **Sobras na pasta do autor (`OneDrive\Desktop\ESCRITORIO`):** os `.pt.json` baixados, com cópias repetidas "(1)" a "(4)" (o Thoreau saiu 5 vezes por causa das tentativas). Nada no repositório depende deles; podem ser apagados. A Biblioteca do navegador dele tem agora os 9 livros, traduzidos.

## 2026-12-02 · Estante dos livros reais e segunda tradução do catálogo (Sêneca, Brevidade da Vida)

- **Decisões do autor ("b e pode publicar, 3 gere as traduções"):** (b) mostrar os 9 livros como uma estante; publicar a remoção do Degrau 0 (**publicado**, deploy `8702b3f` conferido: `ingles-degrau0.js` dá 404 e o arquivo do Epicteto responde 200); gerar as traduções dos outros livros.
- **Estante (Livro da semana, app de hoje):** cada um dos 9 livros mostra autor e título, tamanho (mil palavras), **tempo de leitura** (150 palavras por minuto, a média que o app usa: Epicteto "cerca de 55 min", Noites Brancas "cerca de 2 h 15 min"), a etiqueta **"o mais curto"** (só o Epicteto) e **"tradução pronta (automática, em revisão)"** ou **"sem tradução pronta ainda"**; em português e inglês. A lista agora fica **aberta** também durante um plano em andamento. A bandeira `tr` de cada livro está em `ROTEIRO` (`ingles-semana.js`) e **o teste ES2 garante que ela bate com os arquivos `assets/livros/*.pt.json`** (nem arquivo sem bandeira, nem bandeira sem arquivo).
- **Tradução nova no catálogo:** `seneca-brevidade-da-vida.pt.json` (46 parágrafos, 348 frases, nenhuma vazia, 60,7 KB), gerada pelo Chrome do autor, com a origem declarada ("automática, ainda não revisada pelo autor"); o teste CT7 a confere contra o texto do livro. Ficam prontos: Epicteto e Sêneca (Brevidade).
- **Defeito achado e corrigido no botão de exportar:** a mensagem "Arquivo gerado: …" sumia em até 2 s porque a atualização periódica do botão a apagava; agora fica 10 s (teste CT5b, conferido por mutação).
- **(DIAGNÓSTICO EQUIVOCADO, corrigido na entrada de cima)** Bloqueio ao gerar o resto (7 livros: Thoreau, Emerson, Platão, Sêneca Paz de Espírito, Noites Brancas, Tolstói, Stevenson):** o Chrome do autor só deixa o **primeiro** download de uma página sair e o deixa pendente (`.tmp` na pasta Downloads, que some quando a página muda); os seguintes são bloqueados, mesmo com clique real. Thoreau e Emerson já estão traduzidos e guardados no navegador do autor (53 e 55 parágrafos), faltando só tirar o arquivo de lá. Tentativas descartadas: ler o JSON pela ferramenta (truncado em ~1,5 mil caracteres e base64 bloqueado), copiar para a área de transferência (exige gesto do usuário) e um receptor local em 127.0.0.1 (**o sistema negou iniciar o processo em segundo plano; não foi contornado**). Opções para o autor na conversa de 2026-12-02.
- **Efeito colateral no navegador do autor:** a Biblioteca dele recebeu os livros Epicteto, Sêneca (Brevidade), Thoreau e Emerson (traduzidos). Nada foi apagado.
- **Testes:** `test_ingles_modulos.ps1` 273 → **277** (ES1 a ES3 estante; CT5b); suítes do app novo e bateria de aparelhos (145) verdes.

## 2026-12-02 · Só livros reais: as seis fábulas do Degrau 0 saem do site

- **Decisão do autor:** "as pequenas histórias de 1 a 6 não tenho mais interesse; a ideia é aprender a construir linguagem, audição e leitura com os livros reais. Retire-os e vamos enfatizar os livros reais." Substitui a Q3 (adaptações como ponte) e cancela as adaptações por IA dos degraus 0 a 2 (`docs/07`, seções 10 e 11, e as linhas do inventário e do roadmap R6).
- **Saiu:** `ingles-degrau0.js` (o bloco "Degrau 0 · Primeiras histórias" da Biblioteca), `assets/livros/degrau0-primeiras-historias.txt`, a chave `degrau0-<n>` do catálogo de traduções, as menções no manual (português e inglês: tabela, "Primeiro dia", "Biblioteca e livros", nuvem e declaração de IA) e no LEIAME dos livros, e os testes **DG1–DG7** (`test_ingles_modulos.ps1` 280 → **273**).
- **Ficou e passa a ser o centro:** o **Livro da semana** (9 livros reais de domínio público), o plano de 7 dias, o fechamento da semana e o envio de livros do próprio aluno. O manual agora diz "Comece por um livro de verdade" e, para quem está começando do zero, aponta o menor livro do roteiro, o **Enchiridion, de Epicteto** (cerca de 8 mil palavras, semana 3), com os quatro passos de leitura, escuta devagar, shadowing e palavras novas aplicados ao livro real. O app novo não tinha nada do Degrau 0.
- **Não apagado: os dados do autor no navegador.** As seis histórias que ele já abriu continuam na Biblioteca dele como textos comuns (com a posição de leitura e as palavras ouvidas, que entram nas estatísticas); ele pode excluí-las pelo botão de excluir da lista. Nada foi apagado do aparelho dele.
- **Conferido:** todas as suítes e a bateria de aparelhos passam; não sobrou referência ao Degrau 0 no código nem no manual.
- **Para "enfatizar os livros reais" ainda cabe decidir (propostas, nada feito):** (a) o texto de abertura da Biblioteca ("Leia em um idioma, ouça no outro.") citar os livros reais; (b) mostrar os 9 livros do roteiro como uma estante visível na Biblioteca, com autor, tamanho e se já têm tradução pronta; (c) a ordem do roteiro: hoje a semana 1 é *Noites Brancas* (20 mil palavras) e o menor livro é o Epicteto (8 mil).

## 2026-12-02 · Primeira tradução do catálogo: Epicteto, Enchiridion

- **Pedido do autor:** começar pelo menor livro ("pode ser o menor"). **Feito pelo Chrome do computador do autor**, com o botão publicado: o livro foi trazido para a Biblioteca (como o roteiro faria, semana 3), **Traduzir tudo** (Tradutor do Chrome, en→pt, 124 parágrafos em 18 s) e **Exportar tradução para o catálogo**. O arquivo está em `site/assets/livros/epicteto-enchiridion.pt.json` (v1, 124 parágrafos, 377 frases, nenhuma vazia, 44,6 KB).
- **Qualidade (amostra de 4 frases lidas):** boa, com defeitos típicos de máquina (ex.: "E assim prossiga" com maiúscula depois do ponto e vírgula); 13 frases ficaram iguais ao original (nomes e termos). **Origem declarada na tela e no arquivo: "Tradução automática do Chrome (computador), ainda não revisada pelo autor".** Falta a **revisão do autor (Q8)**; depois dela, trocar a `origem` do arquivo.
- **Teste novo:** CT7 confere **cada** arquivo `*.pt.json` real do catálogo contra o texto do livro (mesmo número de parágrafos e de frases, nenhuma frase vazia, chave certa, origem declarada); estragar o arquivo faz o teste falhar. Na bateria de aparelhos, **H11**: nos 5 perfis sem Tradutor (celular em pé, pequeno, deitado, tablet, TV, e-reader) o Epicteto real abre em português a partir do catálogo.
- **Testes:** `test_ingles_modulos.ps1` 279 → **280**; `test_dispositivos.ps1` 139 → **145**.
- **Efeito colateral no navegador do autor:** o livro *Epictetus — The Enchiridion* agora está na Biblioteca dele (traduzido). O download deixou `3781ba88-….tmp` na pasta Downloads (o Chrome não renomeou o arquivo; o conteúdo é o JSON completo e já foi copiado para o repositório); pode apagar.
- **Próximos livros, do menor para o maior:** Sêneca (Brevidade da Vida, ~10,6 mil palavras), Thoreau (9,4 mil), Emerson (10,1 mil), Platão (11,3 mil), Sêneca (Paz de Espírito, 13,3 mil), Noites Brancas (20,2 mil; **já está todo traduzido** na Biblioteca do autor), Tolstói (25,8 mil), Stevenson (25,6 mil) e as primeiras histórias (`degrau0-<n>`).

## 2026-12-02 · Traduções prontas no catálogo (opção A) e botão da leitura limpa

- **Decisões do autor ("1 ok, 2 a, 3 ok pode"):** publicar a leitura limpa e o conserto de layout (publicado: deploy do commit `b217704` conferido no site); para a **tradução no celular, opção A** (traduções prontas dos livros da Biblioteca dentro do site); criar o **botão** da preferência da leitura limpa.
- **Botão da leitura limpa:** Configurações do app de hoje (`#lb-limpo-cfg`: Automática · Sempre · Nunca) e tela Dados do app novo (`#dad-limpo`); a mesma preferência `dd-ingles-limpo` nos dois; texto em português e inglês.
- **Traduções prontas (`ingles-catalogo.js`, app de hoje):** `assets/livros/<chave>.pt.json` (v1, alinhado frase a frase com o texto; formato e fluxo em `assets/livros/LEIAME.md`). Ao abrir um livro do roteiro (ou das primeiras histórias), a tradução pronta entra, fica gravada no banco (`tr`, chave `id:parágrafo`) e **substitui** a tradução automática guardada (era só cache de máquina). **Arquivo que não casa com o texto, ou que não existe, é ignorado.** A tela declara a origem ("automática, ainda em revisão pelo autor"). Botão **Exportar tradução para o catálogo**: aparece num livro do catálogo todo traduzido pelo Tradutor do Chrome e baixa o arquivo pronto (sem download, mostra o texto para copiar). Funciona em qualquer aparelho, sem internet e sem enviar texto a ninguém.
- **Ainda não há nenhum arquivo de tradução no catálogo:** falta gerar um por livro (computador, "Traduzir tudo" + exportar) e **o autor revisar (Q8)**. Até lá o celular continua sem tradução nesses livros. O app novo ainda não lê o catálogo (só o app de hoje; o app novo usa o mesmo banco, então já mostra o que o app de hoje aplicou).
- **Testes:** `test_ingles_modulos.ps1` 272 → **279** (LP9 botão; CT1–CT6 catálogo: entra, declara a origem, ignora arquivo torto e ausente, substitui a automática, exporta, esconde onde não cabe); `test_novo_leitor.ps1` 96 → **97** (LM8 botão). **Conferido por mutação** (aceitar arquivo torto e mostrar o botão num livro que já veio do catálogo fazem testes falharem).
- **Processo:** a publicação foi feita numa pasta separada (`ingles-pub3`, worktree) porque outra sessão estava com alterações não commitadas na pasta principal (tela Escrever).

## 2026-12-02 · Leitura limpa nos aparelhos sem mouse, bateria de aparelhos e a tradução no celular

- **Pedido do autor:** testar nas várias tecnologias antes de publicar; no celular a narração toca e a tradução não; nos aparelhos que não são PC, os painéis de configuração saem da tela na leitura e ficam só o texto, a marcação e a narração, e o toque na tela traz os controles de volta.
- **Leitura limpa (nos dois apps):** `ingles-limpo.js` (app de hoje) e `leitor/limpo.js` (app novo), com a mesma regra. Só em aparelho **sem mouse** (`(hover: hover) and (pointer: fine)` falso) e só **enquanto a narração toca**; no computador nada muda. Depois de 3,5 s sem tocar, somem a barra de estudo, o Voltar, o status e o aviso (e, pela mensagem `dd-lab-immersive` do teleprompter, o cabeçalho, o rodapé e o menu do site pai; no app novo, topo, menu, controles e atividades). **O primeiro toque só traz os controles de volta e não pula a narração** (o clique é engolido na fase de captura); com os controles à vista o toque numa frase volta a ser "ouvir dali". Somem de novo 4,5 s depois do último toque; parada a narração, ficam sempre à vista; qualquer tecla (controle remoto de TV) também traz de volta. O teleprompter já é tela limpa e não se mistura. Preferência `dd-ingles-limpo` no aparelho: `auto` (padrão), `on`, `off` (a mesma nos dois apps). Sem `matchMedia`, os controles ficam à vista (o jeito antigo). Uma dica de 3 s ("Toque na tela para voltar os controles") aparece na primeira vez.
- **Bateria de aparelhos (`site/tools/test_dispositivos.ps1`, 139 verificações):** simula celular em pé (390x844), celular pequeno (360x640), celular deitado, tablet, computador, TV e e-reader (600x800, sem voz, sem tradutor, sem `matchMedia`, em tons de cinza) nos **dois apps**: erro de script na abertura, leitura abre, rolagem lateral, alvos de 44 px (app novo), controle cortado nas laterais, folha de notas cabe na tela, narração com voz falsa, narração sem voz (não quebra), leitura limpa só onde deve, mensagem clara sem Tradutor, e que sair da leitura não deixa nada escondido. O app roda dentro de um quadro de tamanho exato (o Chrome sem tela não deixa a janela passar de um mínimo de 500 px). **Conferido por mutação** (um título largo derruba N3 e H3).
- **Defeito real achado e corrigido:** no app de hoje, num celular de 360 px, a barra de estudo (`#lb-study`) empurrava a tela para os lados (363 px de conteúdo numa área de 345 px; botões de texto longo não quebravam). `ingles.css`: itens da barra com `min-width: 0` e texto dos botões quebrando de linha.
- **Tradução no celular (causa, sem mudança de código):** o app usa o **Tradutor embutido do Chrome de computador** (versão 138 ou mais, `window.Translator`), que não existe no navegador do celular; a tela já avisa "Sem tradutor neste navegador" / "Este navegador não traduz neste aparelho". Backup e nuvem levam só o progresso (posição, palavras ouvidas, vocabulário), **nunca o texto dos livros nem as traduções**, então o celular não recebe o que o computador traduziu. **Decisão do autor pendente** (ver conversa de 2026-12-02): (A) traduções prontas dos livros da Biblioteca dentro do site (catálogo, `docs/07` seção 4.6), geradas pelo Chrome do computador e revisadas pelo autor; (B) serviço de tradução online opcional (esbarra na regra de privacidade: texto sairia do aparelho); (C) pacote de traduções exportado do computador e importado no celular.
- **Testes:** `test_ingles_modulos.ps1` 263 → **272** (LP1–LP8 e LP7b: leitura limpa, com aparelho de toque simulado pela troca de `matchMedia`); `test_novo_leitor.ps1` 89 → **96** (LM1–LM7); `test_novo_nucleo.ps1` conta **29 módulos**. **Conferido por mutação** nos dois apps (toque que revela não engolido, pausa que não traz de volta, preferência `off` ignorada, sair da tela sem devolver os painéis). **Armadilha de teste:** o bloco LP do app de hoje roda **por último** de propósito: a voz falsa que nunca termina distorce a estimativa de velocidade da voz que o app aprende (`CPS`) e derrubava o AR4; `R5` (posição de rolagem) é instável sob carga (falhou 1 vez em 5 rodadas, passou 3 de 3 depois), anterior a esta mudança.
- **Não verificado:** só Chrome sem tela com aparelhos **simulados**; falta testar em celular, tablet, Kindle e TV reais. O app de hoje desliga o zoom por pinça (`maximum-scale=1.0, user-scalable=no` no `ingles.html`); é um problema de acessibilidade conhecido, não alterado aqui.

## 2026-12-02 · Palavras invertidas entre os idiomas são marcadas JUNTAS na narração (app novo)

- **Relato do autor:** a transição das palavras compostas atrapalha a leitura; em vez de ficar pulando de palavra em palavra, marcar as duas juntas, para saber que em inglês a ordem se inverte.
- **Causa:** com o áudio em inglês e o texto em português, "laborious diligence" é "diligência laboriosa". O alinhamento acertava cada palavra, mas a marca andava uma palavra por vez e **pulava para trás** (laboriosa, depois diligência), a cada frase com adjetivo e substantivo trocados.
- **Correção:** `alinhar.js` ganhou `mapGrupo` (palavras faladas vizinhas cujo alinhamento volta atrás, ou cai no trecho já coberto, formam um grupo; o grupo cobre do início da primeira ao fim da última palavra alinhada). `marcacao.js` aceita `mapearGrupo` e marca o grupo inteiro de uma vez (classes `grp`, `grp-ini`, `grp-fim`; só troca quando o grupo muda). `novo.css`: sublinhado pontilhado contínuo no grupo, que aparece também em preto e branco e **não muda o tamanho do texto** (nada se mexe na tela). **Sem inversão nada muda** (grupo de uma palavra = o mesmo ponto do `mapPos`). O `mapPos` não foi alterado, então a paridade com o app de hoje (AL1, AL2, 400 pares aleatórios) segue valendo.
- **Teste:** `test_novo_leitor.ps1` 83 → **89** (AL3 e AL4 grupo nos dois sentidos, AL5 ordem direta sem grupo, AL6 sem texto; I1 na tela: sequência O → comerciante → de → [diligência + laboriosa], destaque nunca volta atrás; I2 sem grupo, nada muda). **Conferido por mutação:** sem o `mapearGrupo` na tela, e sem o agrupamento, os testes falham.
- **Não mexe nas setas** (explorar): ali o aluno escolhe a palavra e a equivalente aparece numa etiqueta; não há pulo.
- **Portado para o app de hoje (autorizado: "pode para o de hoje, publique assim que portar"):** o mesmo pulo existia lá, em três lugares. `ingles-alinhar.js` ganhou `DDLab.mapGroup` (o `mapPos` não mudou); `ingles.js` (`setWordAt`, o texto da leitura), `ingles-teleprompter.js` (linha grande, com `mark(k, kf)`, e linha de baixo) e `ingles-legenda.js` (linha de baixo) marcam o grupo junto (classe `grp`); `ingles.css` ganhou o sublinhado pontilhado. **Mudança de comportamento intencional:** o teste AL4 esperava "laborious acende só laboriosa"; agora espera o par junto. O alinhamento antigo também liga a palavra "of" ao par, então o grupo fica aceso por três palavras faladas (antes a marca alternava diligência/laboriosa); melhorar o alinhamento das palavras funcionais ("The" cai em "diligência" nesse exemplo) é outro assunto e não foi tocado.
- **Teste do app de hoje:** `test_ingles_modulos.ps1` 259 → **263** (AL7 `mapGroup`; AL8 teleprompter, frase inteira, nunca volta atrás e grupo nas duas linhas; AL9 texto da leitura; AL10 legenda). **Conferido por mutação nos três pontos** (leitura, teleprompter, legenda): cada um desligado faz o teste certo falhar. `test_ingles.ps1` e as quatro suítes do app novo seguem "tudo certo".

## 2026-12-01 · R2.5h: folha "Comentar o trecho" (Nota, Comentar, Contexto), para todas as telas

- **Autorização do autor:** "CONTINUE, E TRABALHE O FORMATO PARA VÁRIAS TELAS". Branch `feature/r2-5-comentar` (nada commitado, nada publicado). A especificação é a proposta visual aprovada em 23/11 (opção A).
- **Três módulos novos** em `site/novo/assets/js/leitor/`:
  - `regras.js`: retorno da escrita por regras, na hora, sem IA e sem internet (passado, conector, palavra do trecho, meta). Texto em português não é "reprovado": o módulo avisa e não aplica as regras de inglês. Dois defeitos de projeto pegos ao escrever os testes: "a" e "as" existem nas duas línguas (saíram da lista de palavras de inglês) e frases com menos de 5 palavras não têm evidência para decidir o idioma.
  - `notas.js`: notas e comentários do aluno, **só no aparelho** (store `kv` do banco novo, chave `notas:<livro>`; não muda o desenho de nenhum banco e não toca no `dd-ingles`). Falha de gravação **não é engolida**: rejeita e a lista em memória volta ao que era.
  - `folha.js`: a folha. Três abas; abre na frase que estava sendo falada ou tocada; **pausa a narração**; Esc fecha e o foco volta ao botão; setas, Home e End trocam de aba; digitar na caixa não dispara as setas do leitor; apagar pede segundo toque (sem janela do navegador); se não conseguir guardar, avisa em texto e o que foi escrito continua na caixa.
- **Tela do Leitor:** Nota e Comentar ligados (Falar e Escrever seguem desligados). A frase com algo guardado ganha o ponto ● na margem (caractere, funciona sem cor). Correção de passagem: o toque numa frase no modo lado a lado lia `parentNode.dataset.i` (vazio dentro da coluna); agora usa `closest('.lb-para')`.
- **Várias telas (CSS em `novo.css`):** celular em pé = folha que sobe de baixo (posição fixa, acima do menu, no máximo 62% da altura, respeita a área segura do iPhone); a partir de 900 px = coluna de 340 px ao lado do texto, sem cobri-lo; a partir de 1600 px (TV) letra e alvos maiores. Nada depende de cor: aba ativa em negrito com traço, ✓ e ○ são texto. Alvos de 44 px, `prefers-reduced-motion` respeitado, sem recurso novo que precise de API opcional.
- **Testes:** `test_novo_leitor.ps1` 55 → **83 verificações, todas passando** (RG1–RG5 regras; NT1–NT6 notas; F1–F17 a folha, incluindo F14 em janela de 1200 px e F17 numa janela de 420 px). `test_novo_nucleo.ps1` conta agora **28 módulos**. Nucleo, dados e narrador seguem "tudo certo". **Conferido por mutação:** tirar a pausa da narração, deixar a nota na memória quando a gravação falha, e desligar o Esc fazem testes falharem. A mutação também mostrou dois furos nos próprios testes (NT4 passava por coincidência; F1 media depois de a narração acabar sozinha), já corrigidos.
- **Não verificado:** só Chrome sem tela, em 1200 e 420 px. **Falta testar em aparelho real** (celular, tablet, Kindle, TV, Safari do iPhone).
- **Pendente:** a aba Contexto mostra "ainda não há nota" porque o catálogo de notas (`notas.json`, `docs/07` seção 4.6) ainda não existe; gravar a própria voz (opcional e local); tela Escrever; Minhas notas (e o botão de baixar as notas, já feito em `exportarTexto`); as notas **não entram no backup nem na nuvem** (decisão da proposta: o texto fica no aparelho), então só o arquivo exportado as leva.

## 2026-12-01 · Decisões Q5–Q8 e sincronização do `main`

- **Decisões do autor** (registradas em `docs/07`, seções 10 e 11): **Q5** nada pago por enquanto (só voz sintética, navegador e Piper); **Q6** manter o nome e o endereço provisórios; **Q7** não bloqueia, adiada; **Q8** "revisar" (lida como: toda adaptação e nota passa pela revisão do autor, sem amostragem).
- **Git:** `main` local estava 9 commits atrás do `origin/main` (trabalho de R2.2 a R2.5 feito nas pastas `ingles-r2` e `ingles-do-zero-r1`); atualizado só por avanço (`--ff-only`), sem conflito. Nada publicado, nada commitado nesta sessão.
- **Próximos passos propostos:** folha de Comentar, tela Escrever, Minhas notas (R2.5), depois Estante e painel da voz neural (R3).

## 2026-11-23 · R2.5 (parte 3): posição estável e a TELA do Leitor (`#/ler/<livro>`)

- **Autorização do autor:** "SIGA". Fecha a parte técnica da R2.5; faltam só as telas de Comentar, Escrever e Minhas notas (decididas na proposta visual).
- **`posicao.js` (matriz `R`):** posição de leitura estável quando o layout muda (port de `settleAndKeep`, `keepPlace` e dos ouvintes de `resize` e `scroll`): enquanto o texto reflui, nenhuma posição é gravada; quando a altura assenta, volta ao parágrafo certo. Prova com **o app de hoje e o novo lado a lado**: rolar até o parágrafo 60, estreitar a largura de 900 para 420 px, trocar para lado a lado e voltar, e alargar de novo: nos dois a posição continua 60 e nenhuma posição errada é gravada; depois do refluxo a rolagem volta a gravar (90). Os eventos de rolagem e redimensionamento são disparados pelo teste para não depender de quadros de renderização do Chrome sem tela.
- **Tela do Leitor (`tela-leitor.js`), rota `#/ler/<livro>`:** abre o livro do banco do app de hoje (`dd-ingles`: meta, docs, tr, sem alterar o desenho), pinta o texto, LER e OUVIR (pt/en), velocidade, ▶/⏸, modo Leitura ou Lado a lado, toque numa frase para ouvir dali, setas palavra a palavra (Shift = frase), tradução por frase, posição e palavras ouvidas gravadas (espelho mais recente vale), registro de estudo ligado (`iniciarRelogio`), `livro-aberto` e `livro-fechado`. A barra Nota, Comentar, Falar e Escrever aparece **desligada** (próximas telas). CSS: reaproveita `ingles.css` e `narracao.css` do site de hoje, mais `.lei-*` em `novo.css`.
- **Pequenos acréscimos:** `armazem` ganhou `porPrefixo(store, prefixo)` (ler as traduções gravadas de um livro) e `tradutor` ganhou `traduzir(texto, de)` (palavra avulsa, usada pelo alinhamento). O placeholder `#/ler/:livro` de `telas.js` foi removido.
- **Testes:** `test_novo_leitor.ps1` = **55 verificações, todas passando em duas rodadas seguidas** (R1–R5 de posição; T1–T10 da tela de ponta a ponta no app novo: abrir, ouvir, marcação, trocar para português no meio, pausar, tocar numa frase, setas, lado a lado, gravar ao sair, livro inexistente). `test_novo_narrador.ps1` 58, `test_novo_dados.ps1` e `test_novo_nucleo.ps1` (25 módulos) seguem "tudo certo".
- **Pendente:** folha que sobe de Comentar (Nota, Comentar, Contexto), tela Escrever e Minhas notas; a Estante (R3) para abrir livros pela interface; painel da voz neural (R3).
## 2026-11-23 · R2.5 (parte 2): página, marcação em quatro camadas, alinhamento e setas

- **Decisão do autor (proposta visual aprovada, "APROVADO PROPOSTA VISUAL"):** vale a opção A nas três escolhas: (1) notas em **folha que sobe** no celular e **coluna na margem** em tela larga; (2) retorno da escrita por **lista de regras na hora** (sem IA e sem internet; o "jeito natural de dizer" com modelo local fica como extra opcional futuro); (3) **gravar-se é opcional e local** em Comentar e Escrever. Quatro telas aprovadas: Ler e ouvir, Comentar o trecho (abas Nota, Comentar, Contexto), Escrever, Minhas notas. Registrado em `docs/07`, seção 11. A página da proposta está publicada como artefato privado (link no fim da sessão).
- **Feito:** quatro módulos novos em `site/novo/assets/js/leitor/`, todos provados contra o app de hoje, rodando numa moldura, em `site/tools/test_novo_leitor.ps1` (agora **41 verificações, todas passando**):
  - **`pagina.js`:** construir e pintar os parágrafos (texto corrido, estrofe, título, lado a lado, tradução frase a frase, documento grande pintado em partes). **O HTML gerado é igual ao do app de hoje** (M1, M3, M5, M6, M7), então o CSS de hoje vale sem mudança.
  - **`marcacao.js`:** as quatro camadas (parágrafo `.speaking`, faixa de linha, frase `.w.seg`, palavra `.wd.w.now`), ligadas aos eventos `narracao-frase`, `narracao-palavra` e `narracao-estado` do Narrador. Passo a passo, o HTML é igual ao de hoje (M2, M4), inclusive tela em português com voz em inglês e lado a lado.
  - **`alinhar.js` (matriz `AL`):** alinhamento de palavras entre idiomas, idêntico ao de hoje em 400 pares aleatórios; "laborious" cai em "laboriosa" e "diligence" em "diligência" (AL1, AL2); preparar palavras traduz cada uma uma vez e guarda no mesmo cache `dd-ingles-pal-tr` (AL5).
  - **`explorar.js` (matriz `EX`):** setas palavra a palavra com a etiqueta da palavra equivalente. Em 41 passos para a frente e para trás, nos modos inglês, português e lado a lado, a palavra, a frase e a etiqueta são iguais às de hoje a cada passo (EX1, EX2, EX6); a exploração termina quando a narração toca uma frase (EX8).
- **Narrador:** ganhou `posicionar(p, s)` (o ▶ continua de onde a seta parou).
- **Totais:** `test_novo_narrador.ps1` 58, `test_novo_leitor.ps1` 41; o núcleo conta **23 módulos** e segue "tudo certo".
- **Aprendizado de teste:** o app de hoje deixa a classe `speaking` no parágrafo quando a marca é zerada por fora; o teste a remove ao reiniciar o app de hoje. O cache de palavras do app de hoje grava com atraso de 1,5 s.
- **Pendente da R2.5:** posição estável quando o layout muda (`R1–R6`: assentar o layout antes de gravar a posição); a tela do Leitor que junta tudo (cabeçalho, modos, barra de atividades); depois a folha de Comentar, a tela de Escrever e Minhas notas (decididas acima).
## 2026-11-23 · R2.5 (parte 1): Leitor sem tela: texto, Tradutor e Fonte, com paridade

- **Autorização do autor:** "R2.5" (Leitor). **Feito até aqui (a R2.5 ainda NÃO está completa; ver pendências):** três módulos novos em `site/novo/assets/js/leitor/`, todos sem DOM e cada um provado contra o app de hoje (rodando numa moldura) por `site/tools/test_novo_leitor.ps1` (**24 verificações, todas passando**).
  - **R2.5a `texto.js`:** limpeza do PDF e do TXT, versos, idioma e frases (port de `buildLines`, `buildParagraphs`, `looksVerse`, `extractTxt`, `detectLang`, `splitSentences`, miolo do `importFile`). Idêntico ao de hoje em 200 PDFs e 200 documentos de várias páginas aleatórios, 12 TXT (4 de mão e 8 aleatórios, pt e en) e 300 textos para idioma e frases. Cobre a matriz `c2` (2a–2g).
  - **R2.5b `tradutor.js`:** serviço Tradutor (motor local do Chrome ou fábrica injetada): frase imediata com cache, parágrafo com frases em paralelo, bomba de 40 parágrafos à frente da âncora, "traduzir tudo", espera de parágrafo pela narração, falha e ausência de tradutor. Mesmo resultado e mesmo número de chamadas que o app de hoje (4a, 4b, 4d); 4e–4h cobrem cache, sem tradutor, falha e espera. Cobre a matriz `c4`.
  - **R2.5c `fonte.js`:** a Fonte do Narrador feita de documento + Tradutor (port de `textFor`, `nextPiece` e dos ganchos de `runTts` que mantêm a tradução à frente). **Paridade de ponta a ponta** com Narrador, voz do navegador e Tradutor reais em 3 cenários (ouvir no idioma do livro, ouvir em português um livro em inglês, ouvir em português a partir do meio): mesmas falas, frases e palavras ouvidas.
- **Totais:** `test_novo_narrador.ps1` 58 e `test_novo_leitor.ps1` 24; o núcleo conta **19 módulos** e segue "tudo certo".
- **Pendente da R2.5 (nesta ordem):** marcação na tela em 4 camadas (parágrafo, linha, frase, palavra: `5c–5f`, `V4–V8`, `W`), posição estável quando o layout muda (`R1–R6`), setas palavra a palavra (`EX`), alinhamento de palavras entre idiomas (`AL`), tela do Leitor e importação pela interface (a importação por arquivo é da Estante, R3). Essas partes dependem de DOM e de decisões de tela; entram na próxima sessão.
## 2026-11-23 · R2.3 e R2.4: voz neural e PARIDADE do Narrador com o app de hoje

- **Autorização do autor:** "1 SIM, R2.3 E R2.4 R2.5" (commit da R2.2, depois R2.3, R2.4 e R2.5). R2.2 commitada (`cb179cc`). Branch `feature/r2-narrador`, nada publicado.
- **R2.3 feita:** `site/novo/assets/js/narrador/voz-neural.js`: `criarNeural` (port fiel do núcleo de `ingles-voz.js`: sessões, fila única, cache de 30 frases, reprodução, posição pelo texto ponderado, queda para o navegador) e `compor` (contrato único do Narrador: neural quando ativa, navegador quando não ou quando cai; o reinício vai só ao motor que está falando). Lê as preferências `dd-ingles-neural` no mesmo formato de hoje. **Fora deste módulo, de propósito:** o painel de baixar/ativar/remover a voz (é tela de configuração, R3). Privacidade mantida: a síntese roda no aparelho.
- **R2.4 feita:** o teste carrega o **app de hoje** (`../ingles.html`) numa moldura, com o **mesmo motor de fala falso** (fila, fim, eventos de palavra, erro) nos dois lados, e compara o que o aluno ouviria. **Os seis cenários dão sequências idênticas** (texto, idioma, velocidade, entrada na fila à frente, frases e palavras ouvidas): leitura inteira (5 falas, 46 palavras), parar no meio, passo tocando, trocar velocidade no meio (retoma da palavra), áudio em português com tradução, quatro erros de voz.
- **Testes:** `test_novo_narrador.ps1` = **58 verificações, todas passando** (38 de R2.1/R2.2 + 12 da voz neural + 8 de paridade). `test_novo_nucleo.ps1` conta **16 módulos** e segue "tudo certo".
- **Aprendizado de teste:** no app de hoje, `openDoc` chama `speechSynthesis.cancel()`; um motor falso instalado na moldura precisa existir **antes** de abrir o documento (senão o app mostra "Could not read this file").
- **Pendente:** R2.5 (Leitor); painel da voz neural (R3); autorização para commit da R2.3/R2.4.
## 2026-11-23 · R2.2: voz do navegador e laço do Narrador (app novo)

- **Autorização do autor:** "continue" (seguir a ordem aprovada: Narrador primeiro, Leitor depois). Trabalho no worktree `ingles-r2`, branch `feature/r2-narrador` (nada publicado, nada commitado).
- **Feito:** `site/novo/assets/js/narrador/voz-navegador.js` (port fiel de `newUtt`/`speakBrowser`/`canQueueAhead`/`restartCurrent`: fila à frente, estimativa por tempo, vigia de partida, vigia da voz muda, reinício; `speechSynthesis` e relógio **injetáveis**) e `narrador.js` (port de `runTts`/`startTts`/`stopTts`/`stepSentence`/`nextPiece`: token, retomar na palavra, pular sem letra, parar após erros, passo, gancho de treino). Eventos novos declarados: `narracao-estado`, `narracao-frase`, `narracao-palavra`, `narracao-parou`, `narracao-retomou`; `frase-ouvida {palavras,p,s}` reaproveitado (o registro já escuta).
- **Testes:** `test_novo_narrador.ps1` foi de 13 para **38 verificações, todas passando** (a primeira versão deste registro e o commit `cb179cc` diziam 45 por engano) (NV1–NV5c: motor com `speechSynthesis` falsa e relógio simulado; NA1–NA10: laço com voz e fonte falsas, mais um teste de ponta a ponta Narrador + motor). `test_novo_nucleo.ps1` agora conta **15 módulos** (eram 13) e segue "tudo certo".
- **Detalhe de fidelidade:** a parada por erros conta erros **no total** da sessão (como o app de hoje), não "3 seguidos" como dizia o texto do doc 10; mantido de propósito, é paridade.
- **Ainda não coberto (R2.4):** a comparação direta de sequência de falas com o `ingles.js` de hoje, rodando os dois lado a lado; aqui a prova é por comportamento (itens 1–9 do doc 10), não por oráculo.
- **Pendente:** autorização para commit; R2.3 (adaptador do Piper) e R2.4 (paridade com o app de hoje).
## 2026-11-23 · R2.3: voz neural (Piper) atrás do contrato de Voz, no app novo

- **Feito:** `voz-neural.js` (motor do Piper: fila única, cache, fallback, carga preguiçosa; sem tela) e `voz.js` (neural se ativa, senão navegador; recomeço vale para os dois). `narrador.js` pede `voz.preparar` das 2 frases seguintes. App novo: **17 módulos**.
- **Teste:** `test_novo_narrador.ps1` 25 → **35** (NR18a, NR18–NR25), com Piper, áudio e relógio falsos. Conferido por mutação (sem fila única, NR20 falha; sem fallback, NR24 falha; sem a checagem de cancelamento, NR21 falha). `test_novo_nucleo.ps1` espera 17 módulos.
- **Única diferença do app de hoje (deliberada):** a frase atual entra na fila de síntese antes das seguintes. Registrada em `docs/10`, seção 9.
- **Não mexe no app de hoje.** O painel de baixar/ativar a voz fica para as telas. Próxima: R2.4 (paridade com o `ingles.js`).

## 2026-11-23 · R2.2: voz do navegador e Narrador (app novo)

- **Feito:** `site/novo/assets/js/narrador/voz-navegador.js` e `narrador.js` (port fiel de `speakBrowser`, `runTts`, `startTts`, `stopTts`, `stepSentence`), sem DOM e com tudo injetável. Ligados em `site/novo/index.html` (agora **15 módulos**).
- **Teste:** `test_novo_narrador.ps1` 13 → **25** (NR8a, NR8–NR17) com `speechSynthesis` e relógio **falsos**: token, fila à frente, retomar da palavra, estimativa, idioma, erros, palavras ouvidas, setas, treino, 0,1×–3×, vigias. Conferido por mutação (tirar a limpeza da fila ou o token faz NR9/NR8 falharem). `test_novo_nucleo.ps1` passou a esperar 15 módulos.
- **Não mexe no app de hoje.** Próxima: R2.3 (adaptador do Piper), depois R2.4 (paridade com o `ingles.js`).
- **Detalhe e contratos:** `docs/10-r2-narrador.md`, seção 8; `docs/09-nucleo-novo.md`.

## 2026-11-23 · Teleprompter mais fluido (frases longas)

- **Relato do autor:** o teleprompter travava um pouco durante a leitura. **Diagnóstico (por leitura do código, sem perfil no aparelho dele):** não era memória; era trabalho na thread principal durante a animação. O alinhamento de palavras entre idiomas (`ingles-alinhar.js`) tinha custo cúbico na frase, era refeito a cada lote de traduções e rodava no meio do deslize; o rodapé reescrevia ~12 textos a cada palavra. *Noites Brancas* tem frases de 100 a 200 palavras.
- **Correções:** (1) frase com mais de 1.600 pares palavra×palavra alinha só numa faixa de ±16 palavras em torno da diagonal (custo linear; frases curtas seguem com a conta completa, resultado idêntico); (2) `DDLab.alignWarm` calcula o alinhamento da frase atual e da seguinte em tempo ocioso (`requestIdleCallback`), chamado por `render()` do teleprompter; (3) traduções novas não invalidam mais, na hora, o cálculo de frase longa (ele é refeito em tempo ocioso; frase curta continua recalculando na hora); (4) rodapé de estatísticas a cada 250 ms durante a fala (`paintStatsSoon`), e `mark()` troca só as duas palavras que mudam no passo normal.
- **Medição (Chrome, frase de 220 palavras, tempo real):** 66 ms → 14 ms por alinhamento, mesmo resultado. Em aparelho fraco (celular, TV, Kindle) os números absolutos serão maiores, a proporção deve se manter.
- **Teste:** AL6 (frase longa: cada palavra cai na equivalente) em `test_ingles_modulos.ps1`; `test_ingles_modulos.ps1` e `test_ingles.ps1` passam. Branch `fix/teleprompter-fluidez`, não publicado.

## 2026-11-23 · Testes sem resultado: orcamento de tempo virtual do Chrome

- **Defeito do teste (nao do site):** rodadas do `test_ingles_modulos.ps1` terminavam sem a linha RESULTADO (cortadas em 173 a 250 das 259 linhas, sem nenhum FAIL). **Causa:** o Chrome sem tela encerrava ao esgotar `--virtual-time-budget=4200000` (70 min virtuais); com disco/CPU lentos o tempo virtual corre mais depressa durante as esperas por IndexedDB.
- **Correcao:** orcamento subiu para 40000000 (so um teto; o teste termina quando acaba).
- **Conferido:** 6 de 6 rodadas completas (259 linhas, "tudo certo"); antes, cerca de 1 em 3 vinha cortada.

## 2026-11-23 · Noites Brancas, de Dostoiévski, vira o primeiro livro da Biblioteca

- **Pedido do autor:** incluir *Noites Brancas* (1848, domínio público) como primeiro livro da lista.
- **O que mudou:** o roteiro passou de 8 para 9 semanas; *White Nights* é a **semana 1** e os outros livros subiram uma posição (o histórico é por `slug`, então o progresso de quem já leu não se perde). Texto em `site/assets/livros/dostoievski-noites-brancas.txt` (~20 mil palavras, só a novela, sem as outras histórias do volume). **Fonte:** tradução de Constance Garnett (1918), Project Gutenberg #36034; a Standard Ebooks ainda não publica esta obra. O original é em russo, então a Biblioteca traz a tradução inglesa em domínio público; o português vem do Tradutor do Chrome, como nos demais livros.
- **Arquivos:** `ingles-semana.js` (ROTEIRO e textos), `LEIAME.md` dos livros, manual (PT/EN), `test_ingles_modulos.ps1` (L9–L13, Q5–Q7 ajustados para 9 livros e semana 3 = Epicteto).
- **Conferir:** `pwsh tools\test_ingles_modulos.ps1` (resultado: tudo certo). Não publicado; branch `feature/noites-brancas`.

## 2026-11-23 · Teste DG7 estavel (espera pela lista, nao por tempo fixo)

- **Defeito do teste (nao do site):** o DG7 usava `wait(600)` apos trocar o idioma; se a lista do Degrau 0 redesenhava depois, lia estado velho (`toda=false` ou `pouco=true`).
- **Correcao** (`test_ingles_modulos.ps1`): espera ate a linha 1 ficar "done" (ouviu tudo) e ate deixar de ficar (ouviu pouco). Codigo do site intocado.
- **Conferido:** DG7 passou 8 de 8 rodadas. Algumas rodadas terminam sem a linha final RESULTADO (execucao encerrada antes do fim, sem FAIL; tambem acontece no main anterior): investigar a parte.

## 2026-11-22 · Degrau 0: fabula ouvida inteira passa a contar como lida

- **Defeito (relatado pelo autor):** mesmo lendo/ouvindo a historia toda, ela nao ficava concluida. **Causa:** a fabula cabe numa tela, a pagina nao rola e `meta.pos` fica em 0; o Degrau 0 so marcava "lida" com `pos` no ultimo paragrafo.
- **Correcao** (`ingles-degrau0.js`): lida = chegou ao ultimo paragrafo OU ouviu 80% das palavras (`meta.heard`); "em andamento" tambem considera palavras ouvidas.
- **Teste:** DG7 em `test_ingles_modulos.ps1`. Rodadas completas tiveram falhas intermitentes diferentes (G6, L7, A18, TC5), nenhuma ligada ao Degrau 0.

## 2026-11-22 · Manual reescrito (explica o sistema inteiro)

- **Pedido do autor:** reescrever todo o manual explicando como funciona todo o sistema.
- **Feito:** `site/manual-biblioteca.html` (PT e EN) agora tem 12 seções: a ideia (ler, ouvir, falar, escrever), mapa do site e barra do topo, primeiro dia (Degrau 0 ou roteiro), biblioteca e livros, leitor (modos, narração, cores), ler e ouvir, teleprompter, ferramentas de estudo e vocabulário, rotina (sessão do dia e progresso), aparelhos, conta e backup, privacidade, problemas. Corrige o texto antigo que citava "colar texto" (retirado da interface) e acrescenta Degrau 0, seções do menu e Configurações.
- **Teste:** M1 em `test_ingles.ps1` passou a esperar 12 seções por idioma.
- **Não publicado** (regra do autor).


## 2026-11-22 (madrugada) · Testes instáveis do app de hoje: causa e conserto (DG5, TC5, L14, L7)

- **Pedido do autor:** corrigir os testes que oscilavam (DG5, TC5, L14). Eram falhas dos **testes**, não do código do app.
- **Medido antes:** só **5 de 12** rodadas de `test_ingles_modulos` limpas (DG5 falhou em 5, "exceção" em 2, L14 em 1; TC5 e L7 em outras rodadas).
- **Causa raiz** (a mesma que já tinha mordido os testes novos): o Chrome de teste usa **tempo virtual**, e enquanto a página espera o disco (IndexedDB) o relógio corre. Três formas frágeis de esperar:
  1. `until(fn, ms)` com **prazo curto** (ex.: 5000): vencia antes de o disco responder e o teste conferia cedo demais (L7, L14, "elemento nulo").
  2. `wait(600)` **fixo** antes de conferir a tela (DG5): conferia antes de a lista ser redesenhada.
  3. **TC5**: o contador do teleprompter só conta com atividade nos últimos 60 s do relógio do app, e o teste nunca simulava atividade; só passava se o relógio virtual ainda não tivesse corrido 60 s desde o carregamento.
- **Conserto** (só em `site/tools/test_ingles_modulos.ps1` e `test_ingles.ps1`; **nenhum código do app mudou**): `until` passa a tratar o prazo pedido como **piso** (espera até 15 min virtuais); DG5 espera a condição (`until`) em vez de `wait(600)`; TC5 simula a atividade (`pointerdown`) antes de medir.
- **Medido depois:** **20 de 20** rodadas limpas de `test_ingles_modulos` numa máquina normal (antes: 5 de 12). Sob **carga máxima artificial** (12 processos ocupando os 12 núcleos): 8 de 10 limpas e o `test_ingles` (PDF) passou; as 2 falhas foram em **E5** e **L5**, uma vez cada, e não tinham falhado antes.
- **Resíduo conhecido (honesto):** E5 e L5 oscilaram uma vez cada sob carga extrema; **não tenho causa confirmada**, então não alterei nada neles. Se aparecerem em máquina normal, aplicar a mesma receita (esperar a condição, nunca prazo curto nem `wait` fixo) ao teste específico. Ainda há ~159 `wait(N)` fixos nos testes antigos; não reescrevi todos de propósito.
- **Estado final:** `test_ingles` 44, `test_ingles_modulos` 242, `test_novo_nucleo` 30, `test_novo_dados` 41, `test_novo_narrador` 13: todos passando.
## 2026-11-22 (madrugada) · Publicação da R1 e da R2.1 no main, mesclagem com a outra sessão e correção da tela Sistema

- **Publicado (autorizado pelo autor: "commit e publique"):** mesclagem `bc3a789` no `main` (R1a, R1b e R2.1 do app novo), com o site no ar em `ingles.vocealgoritmo.com.br` e o app novo em `/novo/` (prévia, `noindex`). Deploy e endereços conferidos (200), o livro segue no ar.
- **Colisão com a outra sessão, e como foi resolvida:** as duas sessões usam a mesma pasta de trabalho. A outra sessão commitou, junto com o trabalho dela, as **minhas cópias soltas** da R1a (`docs/09` e todo `site/novo/`), que estavam sem commit na pasta compartilhada, e mesclou no `main` antes de mim. Conferi que o que ela publicou era **idêntico** ao meu commit da R1a; a mesclagem então ficou com as minhas versões nesses arquivos (superconjunto: R1b e R2.1) e **juntou as entradas dos dois lados** no `CHANGELOG.md` (Degrau 0, Seções e Roteiro dela + as minhas). Nada dela foi perdido.
- **Regra nova para quem trabalha em paralelo:** trabalho meu fica **sempre commitado** em branch própria na pasta separada (`ingles-do-zero-r1`); nada solto na pasta compartilhada, para a outra sessão não varrer sem querer.
- **Testes do app de hoje no `main` puro:** DG5 (Degrau 0, da outra sessão), TC5 e L14 **oscilam sozinhos**, sem nada meu (medido: `main` puro falhou em 4 de 4 rodadas; a árvore mesclada, em 4 de 4). Não são regressão da mesclagem. Pendente: estabilizar esses testes de tempo.
- **Defeito meu, achado na conferência do que foi publicado:** abrindo o app direto em `#/sistema`, a tela mostrava "HÁ FALHAS" com 12 módulos prontos e nenhum com erro, porque a rota inicial abria **dentro da fábrica do módulo `inicio`**, que ainda estava "iniciando". Correção: `inicio` agora expõe `abrir()` e a rota só abre **depois** do fim do boot. Novo teste **NU1b** (abre a página direto em `#/sistema` e confere os 13 módulos prontos). O teste antigo não pegava porque navegava depois que tudo já tinha iniciado.
- **Totais agora:** app novo = **84 testes** (30 núcleo + 41 dados + 13 narrador).
- **Pendente:** R2.2 (`voz-navegador.js` e `narrador.js` com `speechSynthesis` falsa); estabilizar DG5, TC5, L14.
## 2026-11-22 (madrugada) · Vocabulário com função própria e Configurações autoexplicativas

- **Pedido do autor:** não entendia a função da aba Vocabulário; Configurações deveria ter só o que faz sentido e se explicar sozinha.
- **Vocabulário** (`ingles-palavras.js`, `ingles.css`): a aba era só um contador vazio (palavras só entravam tocando num livro aberto). Agora é o **caderno de palavras**: texto "como funciona", contadores novas/aprendendo/dominadas, **Adicionar uma palavra** à mão (significado e frase opcionais; sem significado o tradutor preenche), **palavras do livro da semana** para salvar uma a uma ou todas (a frase vem do próprio livro), lista com busca, revisão e exportação como antes. IDs antigos (`lb-vocab-sum`, `lb-vocab-review`) preservados.
- **Configurações** (`ingles-abas.js`): frase de abertura ("ajustes opcionais, o site funciona sem mexer"), explicação de "para que serve" em Tradução e Voz; o texto técnico longo foi absorvido pela explicação da tradução. Conta, backup e voz neural já tinham texto próprio. Subtítulos das abas sem jargão ("o que não está no menu superior" saiu).
- **Testes:** A16 a A20 em `test_ingles_modulos.ps1` passam. Observação: a bateria tem falhas **intermitentes** (TC5, DG3, DG5, B7, SY7…) que também aparecem sem estas mudanças; não investigadas.
- **Não publicado** (regra do autor).
## 2026-11-22 (noite) · Degrau 0: primeiras histórias (primeiro conteúdo para iniciante)

- **Pedido do autor:** nível iniciante; objetivo de 3 meses = ler, escrever, falar e ouvir em inglês; ~1 h por dia; IA local do Chrome adiada. Primeira versão = Degrau 0 como seção própria da Biblioteca, uma história por dia.
- **Conteúdo:** `site/assets/livros/degrau0-primeiras-historias.txt`, 6 fábulas (~750 palavras, frases curtas, presente e passado simples). Enredos de Esopo (domínio público); **texto reescrito por IA (Claude) como adaptação própria, declarado no `LEIAME.md` da pasta e pendente de revisão do autor** (regra 6, Q8).
- **Código:** novo módulo `site/assets/js/ingles-degrau0.js` (não altera `ingles-semana.js`), carregado em `ingles.html` logo após o Livro da semana. Mostra a seção acima do Livro da semana: 4 passos (ler com tradução, ouvir devagar, shadowing, salvar palavras), contador "N de 6", história de hoje destacada. Cada história vira um documento próprio ("First Stories · N. Título", `meta.x.degrau0 = N`); lida = posição no último parágrafo. PT/EN. Sem recurso opcional obrigatório (só `DDLab`).
- **Testes:** seção DG (6 verificações) em `test_ingles_modulos.ps1`; as três baterias (`test_ingles_modulos` 252, `test_ingles`, `test_novo_nucleo`) dão "tudo certo". Achado: `L13b` pegava o primeiro `.lb-rot-count` da página; a contagem do Degrau 0 usa classe própria (`lb-dg-count`).
- **Pendente:** revisão do autor dos 6 textos; ampliar o degrau 0 (mais histórias, ditado e cartões ligados a cada uma); teste em celular e em largura estreita (regra de plataformas); documentar no `06-biblioteca-modulos.md` e na matriz `08`. Não commitado nem publicado (branch `feature/abas-biblioteca`, que já tinha alterações anteriores não commitadas).

## 2026-11-22 (noite) · Seções no menu lateral e visual organizado

Pedido do autor: separar a Biblioteca em seções, sem perder nada, **escolhidas pelo menu lateral** (não por abas dentro da página), e organizar o visual (alinhado, justificado, margens).

| Item do menu lateral | Conteúdo | Endereço |
|---|---|---|
| BIBLIOTECA | Livro da semana + Sua biblioteca (lista, busca, ordenação) | `#ingles` |
| LEITOR / SUBIR PDF | área de envio (PDF, TXT, EPUB) | `#ingles-leitor` |
| PROGRESSO | Sessão do dia + estatísticas (e Zerar estatísticas) | `#ingles-progresso` |
| VOCABULÁRIO | palavras salvas, revisão, exportar TSV/Anki | `#ingles-vocabulario` |
| CONFIGURAÇÕES | tradução no navegador, voz, voz neural, conta e nuvem, backup do progresso (o que não está no menu superior) | `#ingles-configuracoes` |
| MANUAL DA BIBLIOTECA | (em "AJUDA") | `#manual-biblioteca` |

- **Como funciona:** `sumario.js` ganhou `id` e `pane` por item; `leitor.js` (`loadPage`, `keyOf`) troca de seção sem recarregar a página (mensagem `lab-pane`; um livro aberto é fechado e a posição gravada); `ingles-abas.js` mostra a seção escolhida e troca selo, título e subtítulo. Os módulos acham a âncora da sua seção (`lb-a-week`, `lb-a-sess`, `lb-a-prog`, `lb-a-vocab`; conta e backup usam `lb-pane-cfg`). Nenhuma função foi removida.
- **Retirado:** o bloco "Colar texto" da interface (`ingles-importar.js`). O núcleo ainda tem `DDLab.addText` (Livro da semana, testes) e o EPUB continua aceito. O "colar" do backup do progresso é outra coisa e continua.
- **Visual (`ingles.css`, bloco final):** todos os blocos usam a largura inteira da coluna (textos sem limite de caracteres, para o justificado/esquerda do painel Aa alinhar com cartões e botões), mesmo acabamento de cartão (borda, raio, respiro), títulos no mesmo ritmo, botões e campos com 44 px e grupos de botões alinhados em linha (à esquerda; nas listas, à direita; no celular distribuídos na largura).
- **Roteiro de 8 semanas (redesenho):** cada semana é uma linha em grade (marcador redondo com o número, ✓ preenchido quando lida, anel quando em andamento), título que quebra sem estourar, selo "✓ LIDO" / "EM ANDAMENTO" ao lado do tamanho, botões alinhados à direita (no celular, abaixo, com a largura toda), resumo "N de 8 semanas concluídas" com faixa de 8 segmentos e título sem a barra do tema Papel. Teste L13b (inclui a conferência de que nenhuma linha estoura a largura). Publicado em 2026-11-22 com autorização do autor.
- Manual da Biblioteca atualizado (PT/EN). Testes: seção AB (9 verificações) e F5 em `test_ingles_modulos.ps1`; 1a/1b em `test_ingles.ps1`. `TC5` (tempo do teleprompter) falha também sem estas mudanças; é anterior.
- Publicado em `main` (2026-11-22), com autorização do autor.

## 2026-11-22 (madrugada) · R2 · Narrador: desenho aprovado e R2.1 feita

- **Mapa:** a narração do `ingles.js` (linhas 663–949, ~290) mistura quatro responsabilidades: motor de voz e tempo, laço de reprodução, marcação na tela (DOM) e tradução. Só as duas primeiras são o Narrador; a marcação é do Leitor; a tradução vira serviço atrás de uma interface (`Fonte`). 10 comportamentos a preservar listados em `docs/10-r2-narrador.md`.
- **Decisões do autor:** desenho aprovado; velocidade aprendida por voz só **depois da paridade**; **voz neural (Piper) portada já na R2.3**; **Narrador primeiro, Leitor depois**.
- **R2.1 feita:** `site/novo/assets/js/narrador/ritmo.js` e `vozes.js` (puros) + `site/tools/test_novo_narrador.ps1` com **13 verificações, todas passando**. Cada peça foi comparada com uma **cópia literal do código antigo** em 300 a 600 entradas aleatórias: **0 diferenças**. Sincronia por estimativa simulada (cenários do `test_sync.ps1`): erro médio **0,35 a 0,73 palavra** (limite 1,5), nunca volta atrás, chega ao fim da frase.
- **Tempo simulado:** os testes do Narrador não usam fala nem relógio reais, então **não sofrem da instabilidade por carga da máquina** dos testes de hoje.
- **Totais:** app novo = **83 testes** (29 núcleo + 41 dados + 13 narrador). Núcleo agora com 13 módulos.
- **Pendente:** R2.2 (`voz-navegador.js` e `narrador.js` com `speechSynthesis` falsa); autorização para commit.
## 2026-11-22 (madrugada) · R1b: dados do aluno no app novo (R1 concluída)

- **Autorização do autor:** seguir para a R1b (backup, sincronização e gravação à prova de fechamento), trabalhando na pasta separada `ingles-do-zero-r1` para não colidir com a outra sessão.
- **Feito:** `mescla.js`, `dados.js`, `registro.js`, `nuvem.js`, `telas-dados.js` (rota `#/dados`) em `site/novo/`; eventos do estudo e da nuvem declarados; `armazem.ls` ganhou `getRaw/setRaw` (o código do aparelho do app de hoje é texto puro). `test_novo_dados.ps1` com **41 verificações, todas passando**; `test_novo_nucleo.ps1` segue "tudo certo" (agora com 11 módulos).
- **Paridade provada, não suposta:** o teste carrega o app de hoje numa moldura e compara: a **mescla** (8 casos + **300 pares aleatórios**, byte a byte), o **snapshot** e o **backup nos dois sentidos** (arquivo do novo carregado no de hoje e vice-versa restauram exatamente o mesmo progresso). Backup, sessão e dados são compartilhados entre os dois apps enquanto convivem.
- **Melhoria sobre o app de hoje:** o registro de estudo **lê o storage antes de gravar e soma o pendente**, então uma mescla (backup ou nuvem) feita no meio nunca é sobrescrita por um valor antigo da memória.
- **Matriz de paridade:** BK 11/11, SY 10/10 e S 2/2 passam no app novo (23 de 279). N1/N2 ficam com a infraestrutura pronta (integra ao Leitor na R2); N3–N6 são do painel Progresso (R3).
- **Aviso, testes do app de hoje:** `test_ingles_modulos.ps1` (TC5, L7, L14) oscila conforme a carga da máquina. Medi **igual com e sem a pasta `novo/`** (9 falhas em 12 sem, 6 em 12 com); passam quando a máquina está sossegada. Rodar sozinho antes de suspeitar do código.
- **Correção de contagem:** o núcleo (R1a) tem **29** verificações (não 32); com as 41 de dados, o app novo tem **70** testes (não 73).`n- **Pendente:** autorização para publicar (o `/novo/` só vai ao ar com o merge em `main`); próxima fase **R2 (Motores: Leitor e Narrador)**.
## 2026-11-22 (madrugada) · R1a: núcleo do app novo

- **Autorização do autor:** começar a R1. Escopo desta etapa (R1a): registro de módulos, eventos, armazém com migração e cópia de segurança, preferências, rotas e moldura do app; **R1b** (backup, sincronização, gravação à prova de fechamento) fica para depois, porque exige portar e testar a mescla contra a do app de hoje.
- **Feito:** `site/novo/` (prévia, `noindex`) com `app.js`, `eventos.js`, `armazem.js`, `config.js`, `rotas.js`, `telas.js`, `inicio.js`, moldura e tela técnica `#/sistema`; teste `site/tools/test_novo_nucleo.ps1` com **29 verificações, todas passando** (a primeira versão deste registro e o texto do commit `1ac2cc3` diziam 32 por engano; o certo é 29). As baterias antigas (módulos e núcleo/PDF) continuam "tudo certo". Nenhum arquivo do app de hoje foi alterado. Documento vivo: `docs/09-nucleo-novo.md`.
- **Descoberta crítica (registrada em `07`, seção 7, e `09`, seção 4):** o app de hoje abre `dd-ingles` **fixo na versão 2**; subir a versão no núcleo novo **quebraria o site atual**. Regra: o banco antigo **não é migrado** enquanto os dois apps coexistirem; o app novo usa o mesmo banco sem mudar a versão e guarda o novo em `dd-ingles-novo` (esse sim com migração e cópia automática). Teste `NU6c` garante que o app antigo ainda abre o banco depois do núcleo novo.
- **Aprendizado de teste:** o Chrome headless usa tempo virtual; esperar o IndexedDB sem um timer ativo faz a página parar, e um `open` pode gastar ~100 s virtuais. O teste usa batimento de timer, prazos generosos e orçamento maior (detalhe em `09`, seção 8).
- **Pendente:** R1b; autorização para commit e para publicar (o `/novo/` só vai ao ar com o merge em `main`).

## 2026-11-22 (madrugada) · Desenho da reconstrução (imersão em livros)

- **Pedido do autor:** desenhar o site como **imersão em livros** (ler, ouvir, falar, escrever, entender contextos), não como escola tradicional; reformular o que existe, **cortando o excesso e mantendo o útil**; segurança/duas etapas **adiadas**.
- **Feito:** `docs/07-desenho-reconstrucao.md` (documento-mãe): tese do produto, método (ciclo do livro), jornada (sessão do dia, escada de leitura em 6 degraus), arquitetura em camadas, modelo de dados, contratos entre módulos, telas, inventário manter/fundir/cortar/criar, protocolo "nenhuma função perdida", roadmap R0–R8, riscos e 9 perguntas.
- **Achado:** o plano antigo (`02`, `03`, `04`) era lição-por-nível (escola tradicional) e contradizia o que já funciona (livros). `02`, `03` e `04` receberam aviso de substituição. O roteiro de 8 livros cobre bem os degraus 3–5; **faltam os degraus 0–2** ("do zero"): o maior trabalho de conteúdo.
- **Decisões do autor (Q1–Q4):** falar = shadowing + gravar-se local; conversa = roteiro + retorno por regras; zero = adaptações de domínio público como ponte; reconstrução ao lado, módulo a módulo. Registradas na seção 11 do `07`.`n- **R0 feita:** `docs/08-paridade.md` (matriz de paridade) gerada dos testes atuais: **279 verificações em 39 áreas** (44 do núcleo + 235 dos módulos), cada uma com destino no app novo e fase; mais um quadro de 23 funções de hoje → onde ficam. Hoje todas passam no site atual e estão `[ ]` no app novo. Desenho e R0 commitados na branch `feature/desenho-reconstrucao` (commit `44f1938` + R0).`n- **Pendente:** perguntas Q5–Q8 do `07` (áudio, nome/domínio, sustento, quanto revisar); começar a **R1 (núcleo novo)** com autorização do autor.
## 2026-11-22 (noite) · Backup do progresso (exportar e importar)

- **Decisão do autor:** migrar o progresso do livro para o site novo por **arquivo** (baixar no livro, carregar no site novo).
- **Feito:** bloco "Backup do progresso (arquivo)" na Biblioteca (`ingles-sync.js`): baixar, carregar arquivo e colar texto; reaproveita `snapshot`/`merge`/`apply` da nuvem (nunca apaga, não duplica); livros que ainda não estão no aparelho ficam pendentes (`dd-ingles-pend-docs`) e abrem na posição certa quando entram. Detalhes e limites em `06-biblioteca-modulos.md`.
- **Testes:** seção BK (11 verificações) em `test_ingles_modulos.ps1`; passam no site novo e no livro; o restante das suítes continua "tudo certo".
- **Mesmo código nos dois projetos:** `ingles-sync.js` idêntico no livro (para baixar) e no site (para carregar). O livro só recebeu esta mudança.
- **Aprendizado de teste:** o Chrome headless com `--virtual-time-budget` adianta o relógio quando está parado; esperas curtas (`wait`/`until` de poucos segundos) estouram antes de o IndexedDB responder. Esperar pelo **resultado** (`until` com prazo longo).
- **Aprendizado de PowerShell:** `R` é alias de `Invoke-History`; não nomear funções auxiliares com 1-2 letras (`r`, `rd`, `sc`...).
- **Publicado e conferido no ar (22/11, 21h30 BRT):** `ingles-do-zero` (`54e3ee1`) e `voce.algoritmo` (`8887a3b`). Os dois endereços servem o novo `ingles-sync.js` e o manual atualizado, e o Chrome mostra o bloco com Baixar progresso, Carregar progresso e Colar texto em ambos.
- **Pendente:** teste manual do ciclo completo pelo autor (baixar no livro, carregar no site novo); trocar a aba do livro por link (com aviso para baixar o progresso antes).

## 2026-11-22 (noite) · Site de inglês no ar

- **Publicado:** https://ingles.vocealgoritmo.com.br/ (GitHub Pages, fluxo `.github/workflows/static.yml`, publica só `site/`). Merge `713396f` em `main`. O primeiro disparo (push) falhou porque o Pages ainda não estava ligado; ligado o Pages (`build_type=workflow`, domínio `ingles.vocealgoritmo.com.br`) e rodado o fluxo de novo: build e deploy com sucesso.
- **DNS/HTTPS:** CNAME criado pelo autor no Registro.br e propagado; certificado aprovado; HTTPS obrigatório (301 de http para https).
- **Conferido no ar:** páginas, scripts, fontes, Piper e livros respondem 200; Chrome headless renderiza a casca com o menu (Biblioteca, Manual); o livro (`vocealgoritmo.com.br`) segue 200; CORS do Supabase aceita a nova origem.
- **Aprendizado:** o primeiro push em `main` sempre falha se o Pages não estiver ligado antes; ligar o Pages **antes** do merge nos próximos projetos.
- **Pendente:** login por código digitado no navegador no endereço novo; migração do progresso local (origens diferentes); trocar a aba do livro por link e arquivar o código de inglês de lá.
## 2026-11-22 · Separação do livro e do site de inglês

- **Decisão do autor:** dois projetos independentes, cada um em sua página; o inglês será reconstruído. Endereço: subdomínio `ingles.vocealgoritmo.com.br`. A aba de inglês do livro vira link, **depois** do site novo estar no ar. Ver `05-separacao-do-livro.md`.
- **Feito (local, na branch `feature/separacao-site`, nada publicado):**
  - `site/`: todo o aplicativo de inglês do livro copiado (58 arquivos), incluindo a melhoria ainda não publicada que mostra na tela o motivo técnico da falha de envio do código.
  - Casca própria (`site/index.html`, `leitor.js`, `sumario.js`) sem capítulos, ANT/PRÓX, Raio-X e estatísticas do livro; todas as funções da Biblioteca mantidas.
  - `supabase/`: esquema e passo a passo copiados.
  - Testes adaptados e **passando**: `site/tools/test_ingles_modulos.ps1` e `site/tools/test_ingles.ps1`.
  - Documentação: `docs/05-separacao-do-livro.md`, `docs/06-biblioteca-modulos.md`, `CLAUDE.md`, `README.md`.
- **Supabase conferido de ponta a ponta (22/11, 23:5x):** projeto `hsesqfvggpazutmkdqto` no ar; sem login, `progress` bloqueada (401). Com a senha de app do Gmail trocada, o envio do código funcionou (HTTP 200, e-mail chegou com o assunto "Seu código de acesso"); o código foi aceito (`/auth/v1/verify` 200, conta confirmada). Logado: leitura da própria linha 200 (já existia uma linha de `progress`, gravada por um aparelho do autor); gravar linha de outra pessoa **bloqueado** (403, RLS); ler linha de outra pessoa volta vazio. Nenhum dado foi gravado no teste.
- **Preparação da publicação (22/11):** autor mandou tornar o repositório público e fazer o commit. Varredura de segredos limpa. Criados `.github/workflows/static.yml` (publica só `site/`) e `site/CNAME`. Pages desligado até autorização do merge em `main`. DNS no Registro.br: ver `docs/05`, seção 7.`n- **Pendente:** merge em `main`/Pages, visibilidade do repositório e Pages, DNS, repetir o login no endereço novo, migração do progresso local, troca da aba no livro.
- **Como conferir:** `cd site; pwsh tools\test_ingles_modulos.ps1` e `pwsh tools\test_ingles.ps1` (precisam do Chrome; saem com "tudo certo").
