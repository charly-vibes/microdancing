---
tags: [pipeline-run:tdd-ro5-2026-12-09-fix-just-new-scaffold, pipeline-step:quality-ledger]
---

QUALITY LEDGER x6n.1 (fix just new scaffold).

Changed:
- justfile: content_dir/output_dir con env_var_or_default (contrato de build.sh), langs := 'es en', set positional-arguments, recetas new/list reescritas (validacion de slug/series/order/idioma, nullglob en vez de ls, un solo case por receta), receta test-scaffold, ci corre build antes de test-scaffold.
- scripts/test_scaffold.sh (nuevo, 9 secciones): contrato de entorno, layout/frontmatter, llegada al build, list por idioma, duplicados (mismo dia, otra fecha, legacy plano), 8 entradas invalidas sin efectos, inyeccion de comandos con centinela, serie posicional.
- .github/workflows/deploy.yml: step 'Test scaffold'. lefthook.yml: bash -n scripts/*.sh.
- AGENTS.md: comandos y Formato de Posts (content/posts/<lang>/<YYYY-MM-DD>-<slug>.md con lang y series opcional).
- .agents/commands/nuevo-post.md (hardlink de .claude/commands/nuevo-post.md): usar 'just new <lang> <slug>' en vez de escribir a mano.
- .beads/issues.jsonl: nuevo ticket microdancing-hxu (just preview).

Verified:
- just test-scaffold -> exit 0 (aislado en mktemp; git status sin restos).
- just ci -> exit 0 (check-deps, feed, a11y, newsletter, build, scaffold).
- RED previo al fix: 'justfile does not contain recipe probe' + bug reproducido aislado (post huerfano, build sin posts).
- Testers en carril distinto (green y refactor): exit 0 y hallazgos concretos; reviewer independiente lane review: 1 critical, 3 high, 5 medium.
- Casos borde manuales: series sin order, order 0, lang fr, slug duplicado de otra fecha, inyeccion 'bug$(touch ...)' -> todos rechazados sin escribir.

Review:
- RO5U verdict needs-work. C1/H1/H2/H3 corregidos con tests. Medium: M1, M2, M3, M5 corregidos; M4 diferido a microdancing-hxu (fuera del contrato). Low: L1-L4 corregidos, L5 documentado (lang/series son forward-compat para x6n.2).

Risks:
- lang: y series en el frontmatter todavia no tienen consumidor; el nav 'Parte N de M' y la validacion de build llegan en x6n.2. Un post con series_order duplicado hoy no falla el build.
- just publish y drafts/ siguen escribiendo plano en content/posts/<lang>/ (x6n.6 los decide); un post publicado por esa via no escribe lang:.
- El carril tester del pipeline depende de .pi/settings.json (deepseek): el modelo por defecto de pi esta con cuota agotada hasta 2026-12-11; sin ese archivo, 'wai pipeline spawn' muere con 429.

Next:
- Aprobacion humana (wai pipeline approve) y commit partido en dos: 'style(justfile): just --fmt' y 'fix(scaffold): ...'. Despues, x6n.2.
