---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-py7-series-vacia-se-ignora-en-silencio, pipeline-step:orient]
---

PLAN py7: DESIRED: frontmatter con 'series:' o 'series: ""' (clave presente, valor vacio) hace fallar el build con 'Error: series vacía en <archivo>' (mensaje con acento, consistente con 'series inválida'); clave ausente sigue siendo 'sin serie' normal. OUT OF SCOPE: no tocar validacion kebab-case existente, ni series_order, ni otros mensajes. TESTS (test_series.sh seccion 15): 15a fixture con post 'series:' desnudo -> build falla y log contiene 'series vacía en' + ruta del archivo; 15b con 'series: ""' -> igual; control: post sin clave series sigue compilando (cubiert por secciones previas, se re-verifica con just ci). NARROW: bash scripts/test_series.sh. FULL: just ci. FILES: scripts/build.sh (series_prepare), scripts/test_series.sh.
