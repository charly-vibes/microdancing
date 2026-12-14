---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-837-render-template-sustituye-en-pasadas-sucesivas-inyeccion-de-plantilla, pipeline-step:green]
---

GREEN 837: render_template reescrito como UN awk por llamada: los pares viajan indexados K0/V0...+RN por ENVIRON (los keys con '-' no son nombres de env validos), BEGIN arma el mapa, y el escaneo por linea es left-to-right: el texto insertado va al buffer out y nunca se re-escanea (un valor con {{otra-clave}} queda literal); marcador desconocido queda literal; '}}' sin apertura se preserva. Menos procesos (1 awk vs N). Test lane: revert+apply+test_series OK + test_feed OK (exit 0 ambos). just ci exit 0 local.
