---
tags: [pipeline-run:tdd-ro5-2026-12-14-publicar-serie-resonant-coding, pipeline-step:ship-close]
---

QUALITY LEDGER x6n.5 (publicar serie Resonant Coding es/en).

CAMBIOS:
- content/posts/{es,en}/2026-01-25-resonant-coding{,-guia,-guide}.md: solo frontmatter (series: resonant-coding, series_order 1/2); texto, fechas, URLs y translations intactos.
- templates/metadata-{es,en}.yaml: series-resonant-coding: 'Resonant Coding'.
- scripts/build.sh: build_index imprime <p class=series-tag>Titulo</p> (texto plano, sin enlace) cuando el post pertenece a una serie; reusa SERIES_TITLE de series_prepare (misma fuente que el nav del post, no divergen); escape via html_escape() — de paso se elimino la duplicacion inline del escape de title/summary (refactor).
- templates/assets/style.css: .post-card .series-tag (0.85rem, margen con dependencia documentada).
- scripts/test_series.sh: seccion 12 (card_info: etiqueta texto plano exacta, 1 enlace por tarjeta, etiqueta derivada por idioma, tarjeta sin serie sin etiqueta).
- llms.txt: Key Posts -> seccion Series con las 4 URLs (2 partes x es/en).
- README.md: seccion ## Series (contrato kebab-case, series_order obligatorio 2+, numeracion posicional, errores de build, verificacion).

METER DEL TICKET: just ci exit 0 + greps del AC en verde ('Parte 1 de 2'/'Parte 2 de 2' en es, 'Part 1 of 2'/'Part 2 of 2' en en, enlaces cruzados rel prev/next, series-tag en ambos indices) + test_a11y en verde. Pass-to-pass: feeds sin series (0 menciones), posts sin serie byte-identicos (fixtures secciones 3/13).

PROCESO: rojo primero (seccion 12 de test_series fallo con series-tag=NONE antes del build_index nuevo; greps del AC rojos sobre build real), verde con tester distinto (spawn test-green sobre /tmp/x6n5-green.diff, GREEN confirmed), refactor con tester distinto (spawn test-refactor sobre /tmp/x6n5-refactor.diff), RO5U pass (0 critical, 0 high, 1 medium corregido, 3 low aceptados), fixes verificados con just ci.

FOLLOW-UPS: (1) recortar de microdancing-x6n.3 la etiqueta de tarjeta del indice (ya implementada aqui; x6n.3 queda pagina de serie + page-h1); (2) el copy de 'Parte N de M' es el ya revisado por el autor en x6n.2 — no hay copy nuevo que revisar (HITL del ticket satisfecho); (3) llms.txt y README son co-modificados por x6n.6 y dnr — re-anchor antes de cerrar esos.
