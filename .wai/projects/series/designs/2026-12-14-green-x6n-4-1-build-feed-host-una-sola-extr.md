---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:red]
---

GREEN x6n.4: (1) build_feed: host= — una sola extraccion por feed; (2) en el loop de posts: sid=; cat_name vacio o series_title lang sid (series_title solo lee metadata y capitaliza, NO depende de los arrays SERIES_* que build_feed no puede usar porque series_prepare los resetea por idioma y corre fuera del loop); sexto campo del row con el nombre crudo (tab saneado como title); (3) render por item: si el nombre no es vacio, cat_var= newline + 6 espacios + <category domain=host>xml_escape(nombre)</category> (tecnica series-nav: etiqueta completa como variable, sin condicionales en el template); (4) templates/rss-item.xml: {{category}} pegado al final de la linea <description> para que items sin serie queden byte-identicos. Verificacion: just test (feed con las 3 aserciones nuevas), just ci completo, diff doble-build: solo rss.xml cambia (items con serie agregan la linea de category).
