---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:green]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:green]
---

GREEN x6n.4 verificado. Comandos: just test -> RSS OK + Casos límite OK + Escape de category OK (aserciones nuevas: presence/absence de category, domain exacto charly-vibes.github.io, texto 'Nombre Serie' por fallback capitalizado, texto 'Serie & <Prueba>' con escape XML via parser ET y crudo con &amp;); just ci -> exit 0 (7 suites). Pass-to-pass doble build (HEAD vs árbol): diff -rq excluyendo rss.xml/feed.xml VACÍO (posts, índices, páginas de serie, assets idénticos); en los feeds solo cambian lastBuildDate (timestamp) y 2 líneas de category nuevas por feed (los 2 posts de Resonant Coding). Feed real: `<category domain="charly-vibes.github.io">Resonant Coding</category>` x2 en es, en y feed.xml raíz.

Implementación: build_feed extrae cat_host de site_url una vez; el loop de posts lee la clave series y resuelve cat_name con series_title (independiente de SERIES_*), 6to campo del row; render inyecta newline+indent+<category> completo solo cuando hay serie; rss-item.xml con {{category}} al final de la línea de description.

