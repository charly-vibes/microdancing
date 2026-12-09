---
tags: [pipeline-run:tdd-ro5-2026-12-09-series-frontmatter-y-nav-parte-n-de-m, pipeline-step:quality-ledger]
---

QUALITY LEDGER x6n.2 (series en la pagina del post).

Changed:
- scripts/build.sh: html_escape (nodo de texto); series_prepare <lang> (recoleccion, validacion y agrupamiento por idioma), series_title, series_part_label, series_neighbor_label, series_link_html; build_post arma el bloque y lo inyecta como -V series-nav; build_all y el subcomando post preparan series antes de renderizar; el subcomando post deriva el idioma del path y valida coherencia.
- templates/series-nav.html (nuevo) + post.html (-nav$ al final de la linea </header>, para no tocar el HTML de los posts sin serie); metadata-{es,en}.yaml con series-label; style.css con .series-nav.
- scripts/test_series.sh (nuevo, 11 secciones) + receta test-series en el justfile y en ci.

Verified:
- just test-series -> Series OK; just ci -> exit 0 (check-deps, feed, a11y, newsletter, build, scaffold, series).
- Pass-to-pass REAL: build de git archive HEAD vs working tree sobre los 8 posts reales -> posts byte-identicos; el unico diff es assets/style.css (bloque nuevo) y lastBuildDate de los 4 feeds.
- Tester lane (green y refactor) + reviewer lane independiente: ambos corrieron build/test reales. Reviewer: 0 critical, 1 high, 5 medium, 6 low.
- Contraste del bloque nuevo: 5.78:1 (claro) y 6.02:1 (oscuro), AA.

Review:
- RO5U needs-work -> H1 (octal) y M1-M5 corregidos con tests; L3-L6 corregidos; L1 (render_template multi-pasada) diferido a microdancing-837; L2 documentado en el codigo.

Risks:
- Ningun post real usa todavia series: la feature se ejercita solo por fixtures hasta x6n.5 (publicar Resonant Coding).
- El titulo del POST no se escapa en el HTML (pandoc inserta $ crudo): defecto pre-existente, fuera del contrato de x6n.2. El titulo de la SERIE si se escapa.
- render_template sigue sustituyendo en pasadas sucesivas (microdancing-837).

Next:
- Aprobacion humana del gate ship-close, commit y bd close de microdancing-x6n.2. Despues: x6n.5 (publicar la serie real), que es lo que hace visible la feature.
