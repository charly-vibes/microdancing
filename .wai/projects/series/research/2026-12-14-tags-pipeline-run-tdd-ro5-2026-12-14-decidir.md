---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:orient]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:orient]
---

ORIENT x6n.6 (decisión HITL del autor, registrada el 2026-12-14 en sesión con el autor presente). DECISIÓN: opción 2 — no existe drafts/. Borrar del justfile las recetas `publish` (mueve drafts/<file> a content/posts/<lang>/) y `drafts` (lista drafts/*.md), y documentar en el README que los borradores viven en otro flujo: se escriben directamente en content/posts/<lang>/ (en una rama o PR abierto hasta estar listos). Justificación del autor: criterio boring-standards — drafts/ nunca existió en el repo, las recetas son maquinaria muerta que nunca se usó, y el flujo real observado escribe directo en content/posts/.

Alcance exacto: justfile pierde las 2 recetas (líneas ~165-185, únicas referencias a drafts/ del repo junto con .whisper/notes.md que no es doc publicada); README gana una sección corta de borradores (flujo rama/PR, escribir directo en content/posts/<lang>/ con just new); ninguna otra referencia existe (verificado con grep sobre *.sh/*.md/*.yml/justfile — AGENTS.md solo lista build/clean/serve/new/list, no publish).

Meter del ticket: just --list (sin publish/drafts), just --summary (justfile válido), just ci verde. Anti-goals: no agregar dependencias, no tocar el build, no publicar nada nuevo.

Puerta roja: sección nueva en scripts/test_scaffold.sh (la suite que vigila el justfile) que falla hoy porque las recetas existen.

