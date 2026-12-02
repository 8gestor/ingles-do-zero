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
## Traduções prontas (catálogo)

O Tradutor do Chrome só existe no computador; para o texto aparecer em português no celular, tablet, e-reader e TV, cada livro pode trazer a sua tradução num arquivo estático ao lado do texto:

- `assets/livros/<chave>.pt.json`, onde `<chave>` é o slug do livro (`dostoievski-noites-brancas`, `seneca-brevidade-da-vida`…).
- Formato v1: `{ "v": 1, "chave": "…", "de": "en", "para": "pt", "origem": "texto da declaração", "paras": [ ["frase", "frase"], … ] }`. `paras[i]` traduz o parágrafo `i`, frase por frase: **mesmo número de parágrafos e de frases** do livro aberto. Arquivo que não casa é ignorado (o livro abre normal).
- **Como gerar (no computador):** abrir o livro na Biblioteca, tocar em **Traduzir tudo** (Tradutor do Chrome) e, quando terminar, em **Exportar tradução para o catálogo**; salvar o arquivo baixado nesta pasta.
- **Declaração:** enquanto o autor não revisar, a origem diz "Tradução automática do Chrome (computador), ainda não revisada pelo autor" e a tela mostra "Tradução pronta do catálogo (automática, ainda em revisão pelo autor)". Depois da revisão, trocar a `origem`.
- A tradução do catálogo **substitui** a tradução automática que já estivesse guardada no aparelho (ela é só cache); textos do próprio aluno seguem usando o Tradutor do Chrome.

> **Só livros reais (decisão do autor, 2026-12-02):** as seis fábulas do antigo Degrau 0 (primeiras histórias adaptadas por IA) foram retiradas. O catálogo é de obras reais de domínio público; para quem começa do zero, o menor livro do roteiro é o Enchiridion, de Epicteto.
