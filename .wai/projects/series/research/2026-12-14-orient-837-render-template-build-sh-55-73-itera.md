---
tags: [pipeline-run:tdd-ro5-2026-12-14-microdancing-837-render-template-sustituye-en-pasadas-sucesivas-inyeccion-de-plantilla, pipeline-step:orient]
---

ORIENT 837: render_template (build.sh:55-73) itera un awk POR par clave=valor sobre el output acumulado: un valor insertado en la pasada j que contenga {{clave-luego}} se expande en la pasada j+1. Repro verificado por el review x6n.2 y mecanismo confirmado hoy: templates/series-nav.html tiene series-title antes de series-part; un titulo custom (metadata series-<id>) con {{series-part}} sale expandido y malformado. Patron de test existente: seccion 5 de test_series.sh (TPL con metadata custom). Fix previsto: sustitucion de una sola pasada (awk con mapa K0/V0.., escaneo leftmost que NO re-escanea texto reemplazado). Ticket L1 diferido del RO5U de x6n.2.
