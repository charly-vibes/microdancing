---
tags: [pipeline-run:tdd-ro5-2026-12-14-pagina-de-serie-por-idioma, pipeline-step:quality-ledger]
---

QUALITY LEDGER x6n.3 (pagina de serie por idioma, rescopeada: sin etiqueta de tarjeta — ya vive en x6n.5).

CAMBIOS:
- scripts/build.sh: series_prepare guarda SERIES_SLUGS[lang|id] (slugs ordenados por series_order) y SERIES_IDS[lang]; funciones nuevas build_series_page <lang> <id> y build_series_pages <lang> (llamadas desde build_all tras build_index, dentro del loop de idiomas, antes del swap atomico); REFACTOR: load_site_vars <lang> y post_card_html <post> <slug> <href> [series_tag] extraen la duplicacion entre build_index y build_series_page (metadata del idioma + armado de tarjeta).
- templates/index.html: <title>{{page-title}}</title>, meta description {{page-description}}, <h1{{page-h1-class}}>{{page-h1}}</h1> (antes h1 fijo oculto con site-title), css/favicon con {{asset-prefix}}; build_index pasa defaults byte-identicos.
- scripts/test_series.sh: seccion 13 (series_page_checks) — existencia por serie/idioma, h1 visible sin visually-hidden, nav aria-label, skip link, meta description >=10 chars, css ../../assets/, <title> con la serie, tarjetas en orden con enlace ../posts/<slug>.html y 1 enlace, <time datetime>, extracto; post sin serie sin pagina; pass-to-pass del indice.
- README.md: seccion ## Series documenta la pagina de serie (fix M1 del RO5U).

METER DEL TICKET: just test-series exit 0 y just ci exit 0. Pass-to-pass doble-build (HEAD vs arbol): posts es/en byte-identicos, es+en index.html e index raiz byte-identicos; solo archivos nuevos: public/{es,en}/series/resonant-coding.html. Sitio real verificado: <h1>Resonant Coding</h1> visible, <title>'Resonant Coding — microdancing', descripcion 'Resonant Coding — Parte 1 de 2, Parte 2 de 2' (en: Part 1 of 2, Part 2 of 2), tarjetas en orden.

PROCESO: rojo (seccion 13: falta es/series/demo-serie.html), verde con tester distinto (spawn test-green-x6n3, GREEN confirmed), refactor con tester distinto (spawn test-refactor-x6n3, All refactor tests green), RO5U pass (0C/0H/1M corregido/3L aceptados), fixes verificados con just ci.

FOLLOW-UPS: (1) x6n.4 tocara build_feed (co-modificacion de build.sh — re-anchor); (2) la pagina de serie no esta enlazada desde el indice ni el nav (fuera de contrato: las tarjetas no pueden llevar mas enlaces); (3) el selector de idioma de la pagina de serie apunta a la raiz del otro idioma (L1 aceptado).
