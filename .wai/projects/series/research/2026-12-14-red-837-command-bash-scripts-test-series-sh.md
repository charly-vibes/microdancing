---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-837-render-template-sustituye-en-pasadas-sucesivas-inyeccion-de-plantilla, pipeline-step:red]
---

RED 837: command='bash scripts/test_series.sh' -> FAIL 'el titulo de serie no quedo literal: <p class="series-name">Serie Parte 1 de 2 X</p>'. Falla exactamente por el comportamiento faltante ({{series-part}} dentro del valor de series-title expandido por la pasada siguiente). Ajuste de scaffolding: el helper build() tiene TEMPLATE_DIR=$TPL hardcodeado, las builds de la seccion 14 corren inline con su TPL (patron de la seccion 5). 14c (marcador desconocido literal) pasa tambien hoy: es guard de regresion.
