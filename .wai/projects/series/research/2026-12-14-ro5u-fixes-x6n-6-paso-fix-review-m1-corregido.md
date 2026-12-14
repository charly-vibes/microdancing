---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:fix-review]
---

RO5U-FIXES x6n.6 (paso fix-review): M1 corregido — la asercion de README en la seccion 8 de test_scaffold.sh ahora ancla al heading '^## Borradores' (antes grep -qi borradores podia pasar vacuamente por menciones en otras secciones). L1-L3 aceptados con justificacion. Verificacion: just ci exit 0 tras el fix.
