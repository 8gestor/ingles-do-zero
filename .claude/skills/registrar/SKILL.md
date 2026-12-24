---
name: registrar
description: Registra no CHANGELOG e no documento do assunto o que mudou no projeto. Use ao terminar uma mudança ou quando pedirem para documentar.
---

# Registrar

1. Veja o que mudou de fato (`git status`, `git diff`, commits da branch).
2. Acrescente a entrada no topo de `docs/CHANGELOG.md`: data, título, **o que mudou, por quê e como conferir**, e os limites do que não foi testado.
3. Decisão nova: atualize o documento do assunto em `docs/`, trocando o **(?)** pela decisão e a data.
4. Teste criado, alterado ou removido: atualize `docs/08-paridade.md`.
5. Insira só a sua entrada: outra sessão pode estar editando o mesmo arquivo. Não faça commit sem pedido.
