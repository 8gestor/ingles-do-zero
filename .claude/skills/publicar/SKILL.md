---
name: publicar
description: Publica o site de inglês (merge em main e GitHub Pages) e confere o resultado no ar. Só quando o autor digitar /publicar.
disable-model-invocation: true
---

# Publicar

Merge ou push em `main` publica a pasta `site/` em https://ingles.vocealgoritmo.com.br/.

1. `git status` e `git fetch`. Se houver arquivo sem commit que não seja desta tarefa, pare e pergunte (pode ser de outra sessão).
2. Traga `origin/main` para a branch e rode todos os testes (skill `testar`). Qualquer falha: pare.
3. Mostre ao autor os commits e arquivos que vão ao ar e peça confirmação.
4. Registre no `docs/CHANGELOG.md` (skill `registrar`).
5. Envie para `main`, sem `--force`.
6. Acompanhe com `gh run watch`. Se o deploy falhar, rode `gh workflow run static.yml --ref main`.
7. Abra o site e confira a mudança no ar. Diga o que conferiu e o que não conferiu.
