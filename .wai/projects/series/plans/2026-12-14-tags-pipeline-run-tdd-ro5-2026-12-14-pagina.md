---
tags: [pipeline-run:tdd-ro5-2026-12-14-pagina-de-serie-por-idioma, pipeline-step:plan]
---

---
tags: [pipeline-run:tdd-ro5-2026-12-14-pagina-de-serie-por-idioma, pipeline-step:orient]
---

PLAN x6n.3. RED: seccion 13 de scripts/test_series.sh — para fixtures existentes: D1 (demo-serie, 2 partes es) -> es/series/demo-serie.html con: existe, 1 h1 visible (sin visually-hidden) texto 'Demo Serie', meta description con contenido, nav aria-label, skip link #main, css href ../../assets/style.css, 2 tarjetas en orden (parte-uno antes que parte-dos), cada tarjeta 1 enlace a ../posts/parte-<n>.html, <time datetime>, extracto; D2 -> en/series/solo-serie.html (1 tarjeta); D3 -> es/series/compartida.html Y en/series/compartida.html (conteo por idioma); D12 (parcial, 1 parte order 5) -> es/series/parcial.html; posts sin serie -> sin paginas nuevas; pass-to-pass: HTML del indice IDENTICO al actual (page-h1 default site-title + clase visually-hidden, page-description default site-description, page-title default site-title, asset-prefix ../) y paginas de post sin cambios. GREEN: (1) series_prepare guarda SERIES_SLUGS[lang|id] (slugs ordenados) y SERIES_IDS[lang]; (2) build_series_page <lang> <id>: cards desde SERIES_SLUGS (title/date/summary como build_index, link ../posts/<slug>.html), page-h1=titulo de serie sin clase, page-title='<serie> — <site-title>', page-description='<serie> — Parte 1 de 2, Parte 2 de 2' (series_part_label i18n, attr-escaped), asset-prefix=../../, salida OUTPUT/<lang>/series/<id>.html; (3) build_all llama build_series_pages <lang> tras build_index; (4) templates/index.html: h1 -> <h1{{page-h1-class}}>{{page-h1}}</h1>, meta -> {{page-description}}, title -> {{page-title}}, css/favicon -> {{asset-prefix}}assets/...; build_index pasa los defaults que dejan el indice byte-identico. Verificacion: just test-series, just ci completo (a11y con os.walk sobre la pagina nueva), diff pass-to-pass de posts e indices.

