---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:red]
---

RED x6n.6: command='just test-scaffold' -> exit 1, 'FAIL: el justfile todavía tiene las recetas publish/drafts'. Falla esperada por comportamiento presente-que-debe-quitarse (las recetas existen; el README tampoco documenta borradores — segunda aserción que también fallaría). Nota de proceso: la primera versión de la aserción anclaba al inicio de línea y just --list indenta las recetas (falso negativo); se corrigio a match tras strip de indentación ANTES de registrar el rojo, y el primer FAIL registrado ya es del patrón correcto. Agregado en este paso: sección 8 de scripts/test_scaffold.sh (just --list sin publish/drafts tras strip de indentación, justfile sin referencias a drafts/, README menciona el flujo de borradores).
