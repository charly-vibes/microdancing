---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:red]
---

RED x6n.4: command='just test' -> exit 1, FALLAS (casos límite): 'Serie A: item con serie sin <category>' y 'Serie B: item con serie sin <category>'. Falla esperada por comportamiento faltante (build_feed no emite category); el resto de la suite en verde (RSS OK con el invariante nuevo de domain: vacuo porque ninguna category existe todavia; seccion 2b de escape no llego a correr). Agregado en este paso: fixtures serie-a/serie-b (series: nombre-serie, orders 1/2) en test_feed.sh, aserciones de category con domain charly-vibes.github.io y texto 'Nombre Serie' (fallback capitalizado), ausencia de category en los 3 items sin serie, invariante generico de domain en seccion 1, y seccion 2b (copiar templates con series-nombre-serie: 'Serie & <Prueba>' para verificar escape XML en category).
