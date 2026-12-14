---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-py7-series-vacia-se-ignora-en-silencio, pipeline-step:green]
---

GREEN py7: series_prepare distingue clave ausente de clave vacia: si $(yaml_get series) es vacio, grep -q '^series:' en el post -> 'Error: series vacía en <archivo>' + return 1; si no existe la clave -> continue normal. El grep anclado al ':' no colisiona con series_order ni series-*. Test lane: revert+apply+test_series OK + test_scaffold OK (exit 0).
