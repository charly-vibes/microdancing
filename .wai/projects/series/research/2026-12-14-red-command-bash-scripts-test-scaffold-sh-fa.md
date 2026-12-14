---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-hxu-fix-just-preview-path-public-lang-posts, pipeline-step:red]
---

RED: command='bash scripts/test_scaffold.sh' -> FAIL 'preview abrió .../public/posts/2026-12-14-probe.html en vez de .../public/es/posts/probe.html'. Falla exactamente por el comportamiento faltante (ruta sin <lang>/ y con prefijo de fecha). Ajuste de scaffolding: el centinela legacy old-slug.md se elimina al final de la seccion 4 porque el build del recipe preview (dependencia) lo rechazaria.
