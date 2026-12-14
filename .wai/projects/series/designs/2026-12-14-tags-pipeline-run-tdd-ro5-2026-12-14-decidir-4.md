---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:refactor]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:refactor]
---

REFACTOR x6n.6 (evaluación): el cambio es una eliminación (2 recetas borradas, 1 sección de README, 1 aserción nueva de test) — no hay código nuevo que refactorizar ni duplicación introducida. El justfile queda con 19 recetas y sin referencias a drafts/; los comentarios existentes no mencionaban el flujo de borradores (verificado con grep sobre *.sh/*.md/*.yml/justfile: las únicas referencias eran las 2 recetas y .whisper/notes.md, que no es doc del repo).

Alternativa descartada: mover la validación de "sin recetas muertas" a un script propio — sobrediseño; la sección 8 de test_scaffold.sh (la suite que ya vigila el justfile) es el lugar natural y corre en ci.

Verificación: just ci exit 0 sobre el árbol actual (sin cambios de código en este paso).

