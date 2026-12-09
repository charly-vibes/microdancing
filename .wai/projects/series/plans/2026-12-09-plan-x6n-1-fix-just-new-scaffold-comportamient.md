---
tags: [pipeline-run:tdd-ro5-2026-12-09-fix-just-new-scaffold, pipeline-step:plan]
---

PLAN x6n.1 (fix just new scaffold).

Comportamiento deseado:
- just new <lang> <slug> [series] [order] (posicional) crea content/posts/<lang>/<YYYY-MM-DD>-<slug>.md con frontmatter title (derivado del slug, capitalizado), date, lang: <lang>, y series/series_order solo si se pasan ambos.
- Valida lang en {es,en}; falla claro si el slug ya existe en ese idioma (cualquier fecha) y no sobreescribe; si series sin order (o no entero >= 1) falla.
- just list [lang] lista <lang>/<archivo>.md de content/posts/<lang>/, ambos idiomas sin argumento.
- El justfile espeja el contrato de build.sh: content_dir := env_var_or_default("CONTENT_DIR", "content/posts"), asi el test corre aislado.

Fuera de alcance: just publish y drafts/ (x6n.6); validacion de series en el build y nav Parte N de M (x6n.2); render de series; cambios en scripts/build.sh; relajar test_a11y.sh/test_feed.sh.

Casos de test (scripts/test_scaffold.sh, estilo test_feed.sh):
1. just new es probe -> existe <CONTENT_DIR>/es/YYYY-MM-DD-probe.md con title/date/lang: es y H1.
2. just build -> public/es/posts/probe.html existe y 'probe' aparece en public/es/index.html.
3. just list muestra es/probe; just list es lo muestra; just list en no; just list sin argumento lista los dos idiomas (con un post en creado).
4. just new es probe de nuevo -> exit != 0, mensaje claro, archivo intacto (hash igual).
5. just new es serie-demo serie-resonant-coding 2 -> frontmatter series: serie-resonant-coding, series_order: 2.

Comando angosto: just test-scaffold (nuevo; receta + script). Verificacion completa: just ci (con test-scaffold agregado a ci).

Archivos: justfile (recetas new/list/test-scaffold, variable content_dir), scripts/test_scaffold.sh (nuevo). Sin dependencias nuevas.
