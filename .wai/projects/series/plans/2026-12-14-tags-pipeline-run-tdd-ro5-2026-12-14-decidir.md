---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:orient]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:plan]
---

PLAN x6n.6 (opción 2 del autor: no existe drafts/).

RED primero: extender scripts/test_scaffold.sh con una sección nueva "sin recetas muertas" que verifique: (1) `just --list` no muestra `publish` ni `drafts`; (2) el justfile no contiene ninguna referencia a `drafts/`; (3) el README documenta el flujo de borradores (mención a borradores/rama). Hoy falla en los tres puntos (las recetas existen y el README no dice nada) — evidencia roja con la salida literal.

GREEN mínimo: (1) borrar del justfile las recetas `publish` y `drafts` (únicas referencias a drafts/); (2) README: sección corta "## Borradores" después de ## Series — el flujo es escribir directo en content/posts/<lang>/ (con just new) en una rama o PR abierto hasta estar listo; no hay directorio drafts/ ni receta de publicación. Verificación: just --list sin las recetas, just --summary OK, just ci exit 0 (test_scaffold corre dentro de ci).

PASS-TO-PASS: el resto del justfile intacto (new/list/build/ci/serve/preview/series recipes), todas las suites en verde — la única suite que cambia es test_scaffold.sh (sección nueva) y README (sección nueva); build.sh, templates y content sin tocar.

Cierre: bd close x6n.6 con la decisión registrada en el ticket, export de beads, commit; luego cerrar la épica microdancing-x6n (hijos 1-6 todos cerrados).

