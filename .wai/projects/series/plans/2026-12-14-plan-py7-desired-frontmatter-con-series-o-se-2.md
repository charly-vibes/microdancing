---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-py7-series-vacia-se-ignora-en-silencio, pipeline-step:plan]
---

PLAN py7: DESIRED: frontmatter con 'series:' o 'series: ""' (clave presente, valor vacio) hace fallar el build con 'Error: series vacía en <archivo>' (acento consistente con 'series inválida'); clave ausente sigue siendo 'sin serie' normal. OUT OF SCOPE: no tocar validacion kebab-case, series_order, ni otros mensajes. TESTS (test_series.sh seccion 15): 15a post con 'series:' desnudo -> build falla, log contiene 'series vacía en' + ruta; 15b con 'series: ""' -> igual; control sin clave cubierto por secciones previas. NARROW: bash scripts/test_series.sh. FULL: just ci. FILES: scripts/build.sh (series_prepare), scripts/test_series.sh.
