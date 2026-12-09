---
reviews: 2026-12-09-green-fix-just-new-scaffold-implementado-minimo.md
verdict: needs-work
severity: {critical: 1, high: 3, medium: 5, low: 5}
tags: [pipeline-run:tdd-ro5-2026-12-09-fix-just-new-scaffold, pipeline-step:ro5u-review]
---

# RO5U — x6n.1 `just new` / `just list`

Lane review independiente (`subagent:fix-just-new-scaffold:review`) + pasada
propia. Todos los hallazgos verificados ejecutando comandos en fixtures
temporales (`CONTENT_DIR=/tmp/...`) y leyendo los archivos citados.

## Critical

**C1 — Interpolación de argumentos como texto en el cuerpo bash**
`justfile:` recetas `new` / `list`: `{{ slug }}`, `{{ series }}`, `{{ order }}`
dentro de comillas del script.
Evidencia: `just new es 'bug$(touch /tmp/justpwn1)'` ejecutó `touch` y creó
`2026-12-09-bug.md`; `just new es 'a"b'` → `unexpected EOF`; `just new es 'cost$5'`
→ `$5: unbound variable`.
Fix: `set positional-arguments` + `"$1" "$2" "$3" "$4"`, y validar slug antes de
cualquier uso.

## High

**H1 — `series` crudo invalida el YAML y rompe el build**
`just new es c "serie: x" 1` → "Creado:" y luego `just build` falla (pandoc exit 64).
Fix: validar el id de serie (`^[a-z0-9]+(-[a-z0-9]+)*$`) y no interpolar crudo.

**H2 — El gate real de CI no corre `test-scaffold`**
`.github/workflows/deploy.yml` lista `test_feed.sh`, `test_a11y.sh`,
`test_newsletter.sh`, `just build`; sólo `lefthook.yml` pre-push corre `just ci`.
Fix: agregar el step al workflow.

**H3 — El guard anti-sobreescritura se burla con espacios**
`existing=$(ls -1 "$lang_dir"/????-??-??-{{ slug }}.md ...)`: con
`content/posts/es/old slug.md` presente, `just new es "old slug"` tuvo éxito.
Fix: `nullglob` + array, sin `ls`.

## Medium

**M1 — Slug sin validar** (`just new es ""` crea `.md` sin título;
`just new es "hello world"` se acepta).
**M2 — Lista de idiomas duplicada** (`case es|en` x2 + `build.sh:LANGUAGES` +
`test_scaffold.sh:langs`).
**M3 — Docs reproducen el bug**: `.agents/commands/nuevo-post.md` manda escribir
`content/posts/slug.md`; `AGENTS.md` "Formato de Posts" igual.
**M4 — `just preview` apunta a `public/posts/...`**, ruta que el build no genera
(defecto pre-existente en un hunk tocado sólo por `just --fmt`).
**M5 — `find | head -1` con `set -euo pipefail` puede morir por SIGPIPE (141)**.

## Low

**L1** validador python duplicado en el test. **L2** acoplamiento entre pasos del
test (`probe` recalculado). **L3** `ci` construye dos veces. **L4** lefthook sólo
valida `bash -n scripts/build.sh`. **L5** `lang:`/`series` son forward-compat sin
consumidor todavía (x6n.2).

## Verificado OK
Aislamiento del test (nada queda en `content/` ni `public/`), contrato de entorno
(`just --evaluate content_dir|output_dir`), dup mismo día y de otra fecha, `list`
por idioma y ambos, sin dependencias nuevas, `test_a11y.sh`/`test_feed.sh`
intactos, `publish`/`drafts` sin cambio semántico.

