---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:green]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-decidir-drafts-y-just-publish, pipeline-step:design]
---

GREEN x6n.4→x6n.6 (opción 2 del autor): (1) justfile: borrar las recetas `publish` (líneas ~165-179: movía drafts/<file> a content/posts/<lang>/) y `drafts` (~182-185: listaba drafts/*.md) — sin tocar ninguna otra receta; (2) README: sección corta "## Borradores" después de ## Series: no hay directorio drafts/ ni receta de publicación; los borradores se escriben directamente en content/posts/<lang>/ (con `just new`) en una rama o PR abierto hasta estar listos.

Verificación esperada: just test-scaffold -> Scaffold OK (sección 8 en verde); just --list sin publish/drafts; just --summary OK (justfile válido); just ci exit 0 (7 suites). Pass-to-pass: ninguna otra receta cambia; build.sh/templates/content sin tocar.

