# Das Manas — site

Site da Das Manas Sabores (https://dasmanasabores.com.br).

## Pastas

| Pasta | O que é |
|---|---|
| `site/index.html` | O site publicado: um único arquivo, com as imagens embutidas. É só ele que vai para o cPanel. |
| `src/` | Os arquivos de trabalho: `index.html` com as imagens separadas em `src/assets/`. |
| `src/gerar-site.ps1` | Gera `site/index.html` a partir de `src/` (Windows PowerShell). |
| `.github/workflows/publicar.yml` | Publicação automática no cPanel. |

## Como publicar

Toda alteração enviada para a branch `main` que mexa em `site/` é publicada sozinha no cPanel
(aba **Actions** do GitHub mostra o andamento). Também dá para publicar na mão em
**Actions › Publicar no cPanel › Run workflow**.

## Como alterar o site

1. Edite `src/index.html` (e as imagens em `src/assets/`, se for o caso).
2. Gere o arquivo único:
   ```powershell
   powershell -ExecutionPolicy Bypass -File src\gerar-site.ps1
   ```
3. Envie as alterações (`src/` e `site/index.html`) para o GitHub. A publicação acontece em seguida.

Alterações pequenas de texto também podem ser feitas direto em `site/index.html` pelo próprio GitHub
(ícone de lápis), mas aí repita a mesma alteração em `src/index.html` para não perdê-la na próxima geração.
