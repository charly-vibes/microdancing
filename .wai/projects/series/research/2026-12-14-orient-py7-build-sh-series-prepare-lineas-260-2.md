---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-py7-series-vacia-se-ignora-en-silencio, pipeline-step:orient]
---

ORIENT py7: build.sh series_prepare (lineas ~260-261): series=$(yaml_get post series); [ -n ] || continue. yaml_get devuelve vacio tanto si la clave no existe como si existe sin valor ('series:' o 'series: ""') -> el post sale del loop de series en silencio y un typo en el id no se detecta (EDGE-002 del RO5 de x6n.2). Fix: si series vacia pero grep -q '^series:' en el post -> error 'series vacia en <archivo>' y return 1; si la clave no esta -> continue normal. El grep '^series:' no colisiona con series_order (anclado al colon).
