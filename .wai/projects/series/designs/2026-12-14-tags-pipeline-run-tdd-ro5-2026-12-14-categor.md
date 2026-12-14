---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:green]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:design]
---

GREEN x6n.4: (1) build_feed extrae el host de site_url una vez por feed con sed (strip de scheme:// y de todo lo que siga al primer /); (2) en el loop de posts: leer la clave `series` del post con yaml_get y resolver el nombre visible con series_title <lang> <id> — series_title solo lee metadata y capitaliza, NO depende de los arrays SERIES_\* (build_feed corre fuera del loop de idiomas y series_prepare los resetea en cada idioma, así que los arrays de es ya no existen cuando se construye el feed es); sexto campo del row con el nombre crudo (tab saneado como title); (3) render por item: si el nombre no es vacío, la variable category = newline + 6 espacios + `<category domain="host">xml_escape(nombre)</category>` (técnica series-nav: la etiqueta completa viaja como variable porque render_template no tiene condicionales); (4) templates/rss-item.xml: {{category}} pegado al final de la línea de `<description>` para que los items sin serie queden byte-idénticos.

Verificación: just test (feed con las 3 aserciones nuevas: presence/absence, domain exacto, escape XML), just ci completo, diff doble-build de public (solo rss.xml cambia: los items con serie agregan la línea de category).

