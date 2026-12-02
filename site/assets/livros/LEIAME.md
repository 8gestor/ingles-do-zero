# Livros do roteiro de 9 semanas (Biblioteca > Livro da semana)

Textos em inglês de **domínio público**, extraídos das edições da [Standard Ebooks](https://standardebooks.org/) (dedicadas ao domínio público, CC0); a exceção é *Noites Brancas*, tirado do Project Gutenberg (tradução de 1918, domínio público). Cada arquivo traz só o texto do livro, sem notas de rodapé nem introduções de editor.

| Semana | Arquivo | Obra | Tradução |
|---|---|---|---|
| 1 | dostoievski-noites-brancas.txt | Dostoiévski, *White Nights* (só a novela; sem as outras histórias do volume) | Constance Garnett (1918), via Project Gutenberg #36034 |
| 2 | seneca-brevidade-da-vida.txt | Sêneca, *On the Shortness of Life* | Aubrey Stewart |
| 3 | epicteto-enchiridion.txt | Epicteto, *The Enchiridion* | George Long |
| 4 | seneca-paz-de-espirito.txt | Sêneca, *On Peace of Mind* | Aubrey Stewart |
| 5 | platao-apologia.txt | Platão, *Apology* (sem a introdução do tradutor) | Benjamin Jowett |
| 6 | thoreau-desobediencia-civil.txt | Thoreau, *On the Duty of Civil Disobedience* | (original em inglês) |
| 7 | emerson-self-reliance.txt | Emerson, *Self-Reliance* | (original em inglês) |
| 8 | tolstoi-confissao.txt | Tolstói, *A Confession* | Aylmer Maude |
| 9 | stevenson-jekyll-hyde.txt | Stevenson, *The Strange Case of Dr Jekyll and Mr Hyde* | (original em inglês) |

Não colocar aqui traduções modernas protegidas por direitos autorais (por exemplo, a de Gareth D. Williams do Sêneca): o aluno envia esses arquivos pelo próprio navegador, e eles nunca entram no repositório.
## Degrau 0 · Primeiras histórias (para quem começa do zero)

| Arquivo | Conteúdo | Origem |
|---|---|---|
| degrau0-primeiras-historias.txt | 6 fábulas curtas (A Raposa e o Corvo, A Tartaruga e a Lebre, O Menino que Gritou Lobo, O Leão e o Rato, A Formiga e a Cigarra, O Cão e a Sombra) em inglês simples, frases curtas, presente e passado simples | Enredos de Esopo (domínio público). **Texto reescrito aqui por IA (Claude) como adaptação própria; declarado e pendente de revisão do autor.** Não é cópia de nenhuma tradução. |

Ainda **não** aparece no roteiro de 8 semanas (`ingles-semana.js`): o roteiro é de livros longos, uma semana cada. Falta decidir como o degrau 0 entra na tela (ver `docs/07`, seção 3.3).

## Traduções prontas (catálogo)

O Tradutor do Chrome só existe no computador; para o texto aparecer em português no celular, tablet, e-reader e TV, cada livro pode trazer a sua tradução num arquivo estático ao lado do texto:

- `assets/livros/<chave>.pt.json`, onde `<chave>` é o slug do livro (`dostoievski-noites-brancas`, `seneca-brevidade-da-vida`…) ou `degrau0-<n>` (as primeiras histórias).
- Formato v1: `{ "v": 1, "chave": "…", "de": "en", "para": "pt", "origem": "texto da declaração", "paras": [ ["frase", "frase"], … ] }`. `paras[i]` traduz o parágrafo `i`, frase por frase: **mesmo número de parágrafos e de frases** do livro aberto. Arquivo que não casa é ignorado (o livro abre normal).
- **Como gerar (no computador):** abrir o livro na Biblioteca, tocar em **Traduzir tudo** (Tradutor do Chrome) e, quando terminar, em **Exportar tradução para o catálogo**; salvar o arquivo baixado nesta pasta.
- **Declaração:** enquanto o autor não revisar, a origem diz "Tradução automática do Chrome (computador), ainda não revisada pelo autor" e a tela mostra "Tradução pronta do catálogo (automática, ainda em revisão pelo autor)". Depois da revisão, trocar a `origem`.
- A tradução do catálogo **substitui** a tradução automática que já estivesse guardada no aparelho (ela é só cache); textos do próprio aluno seguem usando o Tradutor do Chrome.
