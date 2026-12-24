# 12 · Claude Code no projeto: MCP, skills e agents

| Nível | Para que serve | O que há | Onde |
|---|---|---|---|
| 1 · MCP (conexões) | Dá acesso a um serviço de fora | Supabase, somente leitura | `.mcp.json` |
| 2 · Skills (tarefas prontas) | Passo a passo repetível | `testar`, `publicar`, `registrar` | `.claude/skills/` |
| 3 · Agents (especialistas) | Trabalho separado, que devolve um relatório | `testador`, `revisor-paridade`, `revisor-aparelhos` | `.claude/agents/` |

## Como usar

- Skills: `/testar`, `/publicar`, `/registrar`. A `publicar` só roda quando o autor digita o comando.
- Agents: pedir pelo nome, por exemplo "use o revisor-paridade na área do narrador". Gastam mais tokens.
- Supabase: na primeira vez, abrir o Claude Code nesta pasta, aprovar o servidor e fazer login em `/mcp`.
- GitHub: pelo `gh`, já conectado. Chrome: pela extensão Claude in Chrome. Nenhum dos dois precisa de `.mcp.json`.

## Cuidado com dados

"Somente leitura" impede alterar o banco, mas permite ler a tabela `progress`, com dados de alunos. Consultar só estrutura e contagens, salvo pedido do autor. O repositório é público: nenhuma senha ou token entra em `.mcp.json`.
