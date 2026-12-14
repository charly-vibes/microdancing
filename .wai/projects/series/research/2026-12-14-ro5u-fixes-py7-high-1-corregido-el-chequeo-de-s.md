---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-py7-series-vacia-se-ignora-en-silencio, pipeline-step:fix-review]
---

RO5U-FIXES py7: HIGH#1 corregido — el chequeo de series vacia se acota al frontmatter (sed -n '2,/^---/{/^---/d;p}' | grep '^series:'): una linea 'series:' suelta en el cuerpo (code fence YAML) ya no dispara el falso positivo. Test 15c: post sin clave en fm con cuerpo mencionando series:/series: mi-serie compila sin serie y sin error. LOW#1 diferido como ticket bd (yaml_get whole-file exposure). Suite: test_series exit 0 (15 secciones), just ci exit 0.
