---
tags: [pipeline-run:tdd-ro5-2026-12-14-publicar-serie-resonant-coding, pipeline-step:refactor]
---

REFACTOR x6n.5: build_index duplicaba el escape de texto (& < >) inline para title/summary y repetia el patron para la nueva series-tag; extraido a la funcion html_escape() que ya existia (lineas 32-38, misma semantica: subshell con printf '%s', seguro con el & de bash 5.2+ documentado junto a su definicion). HTML generado identico: lo fijan las secciones 3, 5 y 13 de test_series (escapado exacto 'Serie &amp; &lt;Demo&gt;', sin linea en blanco post-header). Verificacion: just test-series -> 'Series OK', just ci -> exit 0. Diff del refactor: /tmp/x6n5-refactor.diff.
