---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:plan]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-category-de-serie-en-feed-rss, pipeline-step:plan]
---

PLAN x6n.4 (reemplaza al plan anterior que perdió las sustituciones de comandos).

RED: extender scripts/test_feed.sh sección 2 (fixtures) — agregar 2026-01-04-serie-a.md y 2026-01-05-serie-b.md (series: nombre-serie, series_order 1/2) a los fixtures existentes sin serie; aserciones nuevas: los items de serie-a/serie-b llevan exactamente `<category domain="charly-vibes.github.io">Nombre Serie</category>` (fallback capitalizado del id), los 3 items sin serie NO tienen `<category>`, y la sección 1 agrega el invariante genérico: todo `<category>` presente en los feeds reales tiene domain = host de site-url. Escape con `&`: copiar templates al TMP, agregar `series-nombre-serie: "Serie & <Prueba>"` al metadata-es.yaml del fixture, rebuild con ese TEMPLATE_DIR y verificar ET findtext == "Serie & <Prueba>" y el crudo con `&amp;`.

GREEN: (1) build_feed extrae el host de site_url (sed strip scheme:// y path); (2) en el loop de posts: leer `series` del post con yaml_get y resolver el nombre con series_title <lang> <id> (independiente de los arrays SERIES_* que se resetean por idioma); sexto campo del row; (3) render: variable category vacía o newline + 6 espacios + `<category domain="host">xml_escape(nombre)</category>`; (4) templates/rss-item.xml: {{category}} pegado al final de la línea de description (técnica series-nav).

Verificación: just test (feed), just ci completo, diff doble-build de public (solo rss.xml de items con serie cambian; páginas/índices/posts sin cambios).

