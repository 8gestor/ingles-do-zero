---
name: testar
description: Roda os testes do site de inglês (Chrome sem tela, via PowerShell) e resume o resultado. Use quando pedirem para testar, conferir se algo quebrou, ou antes de publicar.
---

# Testar

Rodar de dentro de `site/`, um de cada vez (em paralelo, a carga da máquina faz testes de tempo falharem).

| O que mudou | Scripts em `tools\` |
|---|---|
| App de hoje (`ingles.html`, `assets/`) | `test_ingles.ps1`, `test_ingles_modulos.ps1` |
| App novo (`novo/`) | `test_novo_nucleo.ps1`, `test_novo_dados.ps1`, `test_novo_narrador.ps1`, `test_novo_leitor.ps1` |
| Narração ou teleprompter | os de cima, `test_fluidez.ps1`, `test_sincronia.ps1` e `test_personagens.ps1` |
| Layout, ou antes de publicar | todos os de cima e `test_dispositivos.ps1` |

Comando: `pwsh tools\<script>`.

- Passou: saída com `tudo certo` e código 0. Código 1: há `FAIL`. Código 2: o teste não produziu resultado.
- Informe cada script com o resultado e copie as linhas `FAIL` como saíram.
- Falha de tempo: rode de novo, sozinho, e diga quantas vezes falhou em quantas rodadas.
- Nunca enfraqueça uma verificação para o teste passar.
