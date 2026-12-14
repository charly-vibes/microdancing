---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:quality-ledger]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:quality-ledger]
---

QUALITY LEDGER x6n.4 (categoría de serie en el feed RSS).

CAMBIOS:
- scripts/build.sh: build_feed extrae cat_host del host de site-url una vez por feed (sed strip scheme/path); el loop de posts lee la clave `series` con yaml_get y resuelve el nombre visible con series_title (independiente de los arrays SERIES_\*, que se resetean por idioma y no son usables desde build_feed); sexto campo tabular del row; render inyecta `\n      <category domain="host">xml_escape(nombre)</category>` solo cuando hay serie.
- templates/rss-item.xml: {{category}} al final de la línea de `<description>` (técnica series-nav; items sin serie byte-idénticos).
- scripts/test_feed.sh: fixtures serie-a/serie-b (series: nombre-serie, orders 1/2); aserciones de presence/absence de category, domain exacto, texto por fallback capitalizado, invariante genérico de domain en sección 1, y sección 2b de escape XML (metadata con `Serie & <Prueba>`, parser ET + crudo con &amp;).
- README.md: sección RSS documenta la etiqueta (fix M1 del RO5U).

METER DEL TICKET: just test exit 0 (RSS OK + Casos límite OK + Escape de category OK + Errores OK). Pass-to-pass: diff doble-build (HEAD vs árbol) — diff vacío excluyendo rss.xml/feed.xml; los feeds solo agregan 2 líneas de category por feed (los 2 posts de Resonant Coding) más lastBuildDate (timestamp). Feed real: `<category domain="charly-vibes.github.io">Resonant Coding</category>` en es, en y feed.xml.

PROCESO: rojo (items con serie sin category), verde con tester distinto (spawn test-green-x6n4 sobre /tmp/x6n4-green.diff: just test && just ci verdes), refactor evaluado sin cambios (patrones existentes: series-nav, series_title, saneo de tabs local) verificado por tester distinto (spawn test-refactor-x6n4, VERDICT: PASS), RO5U pass (0C/0H/1M corregido — README RSS — 3L aceptados), ledger.

NOTA DE PROCESO: el spawn de green avanzó el pipeline por su cuenta hasta el paso refactor (lane test con mandato amplio); sin daño (estado consistente, artifacts revisados) — para runs futuros acotar el mandato del spawn a correr el comando de test y reportar, sin comandos wai pipeline.

FOLLOW-UPS: (1) x6n.6 (HITL) decide el futuro de drafts/ y just publish; (2) cerrar la épica microdancing-x6n cuando x6n.6 esté resuelto; (3) build.sh quedó tocado por x6n.3 y x6n.4 en la misma sesión — commits separados por ticket ya lo dejan trazable.

