---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:fix-review]
---

RO5U-FIXES x6n.4 (paso fix-review): M1 corregido — la sección RSS del README documenta la etiqueta category (elemento estándar de RSS 2.0, domain con el host de site-url, escapado como XML; posts sin serie sin etiqueta). L1-L3 aceptados con justificación. Verificación: just ci exit 0 tras el fix (7 suites, incluida test_feed con las aserciones nuevas de category).
