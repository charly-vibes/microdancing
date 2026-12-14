---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:quality-ledger]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:quality-ledger]
---

QUALITY LEDGER x6n.6 (decisión HITL + eliminación de recetas muertas).

DECISIÓN DEL AUTOR (2026-12-14, opción 2): no existe drafts/. Las recetas `publish` y `drafts` se eliminan del justfile; el flujo de borradores es escribir directamente en content/posts/<lang>/ (con `just new`) en una rama o PR abierto hasta estar listos. Justificación: maquinaria muerta nunca usada (drafts/ nunca existió en el repo), criterio boring-standards.

CAMBIOS:
- justfile: eliminadas las recetas `publish` (~15 líneas) y `drafts` (~4 líneas) — únicas referencias a drafts/ del repo; 19 recetas restantes, `just --summary` OK.
- scripts/test_scaffold.sh: sección 8 "sin recetas muertas" — just --list sin publish/drafts (match tras strip de indentación), justfile sin "drafts/", README con heading "## Borradores" (endurecido tras RO5U: antes grep genérico podía pasar vacuo).
- README.md: sección "## Borradores" después de ## Series con el flujo rama/PR.

METER DEL TICKET: just --list sin publish/drafts ✓; just --summary OK ✓; just ci exit 0 ✓ (7 suites, test_scaffold corre dentro de ci).

PROCESO: rojo (sección 8: "el justfile todavía tiene las recetas publish/drafts" — primera versión de la aserción tenía ancla de línea rota por la indentación de just --list, corregida ANTES de registrar el rojo), verde con tester distinto (spawn test-green-x6n6: publish y drafts fuera del listado), refactor evaluado sin cambios (eliminación pura, sin código nuevo), RO5U pass (0C/0H/1M corregido — ancla de heading — 3L aceptados), fixes verificados con just ci.

CIERRE DE LA ÉPICA: con x6n.6 cerrado, los 6 hijos de microdancing-x6n quedan cerrados (x6n.1 y x6n.2 en sesión previa; x6n.5, x6n.3, x6n.4 y x6n.6 en esta sesión) — procede cerrar la épica microdancing-x6n.

FOLLOW-UPS FUERA DE LA ÉPICA (abiertos, sin cambio): a82 (auditoría manual de accesibilidad), 5yk (Buttondown), 837/8pp/py7/hxu/dnr (P3 pequeños), xya (otro repo).

