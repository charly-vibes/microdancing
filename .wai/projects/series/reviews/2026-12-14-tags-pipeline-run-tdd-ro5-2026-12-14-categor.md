---
reviews: 2026-12-14-refactor-x6n-4-evaluacion-sin-duplicacion-nueva.md
verdict: pass
severity: {critical: 0, high: 0, medium: 1, low: 3}
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:ro5u-review]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:ro5u-review]
---

RO5U x6n.4 (5 pasadas sobre el diff del run: scripts/build.sh ~35 líneas, templates/rss-item.xml 1 línea, scripts/test_feed.sh ~70 líneas).

C1 crítico: ninguno. H (high): ninguno — xml_escape en el texto de category (probado con & y <> vía parser ET), domain verificado contra el host real de site-url (invariante en sección 1 + aserción exacta en sección 2), items sin serie byte-idénticos (diff doble-build: solo los feeds cambian, y solo en las 2 líneas de category + lastBuildDate), items/guid/pubDate intactos (secciones 1-2 existentes en verde).

M1 (medio, corregido): la sección RSS del README no mencionaba la etiqueta nueva; agregada una línea que documenta `<category domain="host">Nombre</category>` para posts con serie y ausencia para posts sin serie. just ci re-verificado en verde.

L1 (bajo, aceptado): si site-url viniera sin scheme, el sed dejaría el path en el domain — build_feed ya exige site-url no vacío pero no valida su forma; el contrato del metadata documenta la URL absoluta con scheme.

L2 (bajo, aceptado): el saneo de tabs de cat_name replica el de title/summary en el mismo loop — es el patrón local establecido (los rows son tabulares); extraerlo a helper sería refactor de código que no cambió en este ticket.

L3 (bajo, aceptado): `local category=""` dentro del while — bash permite re-declarar local en cada iteración; es idiomático en este script (ya se hace con title/date en build_index).

Verificación post-fix: just ci exit 0 (7 suites).

