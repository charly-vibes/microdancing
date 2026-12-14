---
reviews: 2026-12-14-refactor-x6n-3-build-index-y-build-series-page-du.md
verdict: pass
severity: {critical: 0, high: 0, medium: 1, low: 3}
tags: [pipeline-run:tdd-ro5-2026-12-14-pagina-de-serie-por-idioma, pipeline-step:ro5u-review]
---

RO5U x6n.3 (5 pasadas sobre el diff del run: build.sh, templates/index.html, test_series.sh; 368 lineas pre-refactor).

C1 critico: ninguno. H (high): ninguno — printf con %s (el % del contenido viaja como argumento, no como formato), os.walk de test_a11y audito las paginas nuevas (1 h1, meta description, nav aria-label, skip link), pass-to-pass doble-build (posts e indices byte-identicos contra HEAD).

M1 (medio, corregido): el README (seccion ## Series escrita en x6n.5) no documentaba la pagina de serie nueva; agregada la linea con la ruta public/<lang>/series/<id>.html, formato y profundidad de rutas. just ci re-verificado en verde tras el fix.

L1 (bajo, aceptado): el selector de idioma de la pagina de serie apunta a la raiz del otro idioma ({{base-path}}/en/), no a la serie traducida — no existe pagina cruzada por serie; decidir eso es alcance de otro ticket si alguna vez se pide.

L2 (bajo, aceptado): load_site_vars setea globals SITE_* sin namespace adicional — unico consumidor secuencial (build_index/build_series_page), colision improbable; el patron de globals ya existe (SERIES_*).

L3 (bajo, aceptado): el match de post por glob [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-<slug>.md depende del contrato del scaffold (prefijo de fecha); es exactamente el contrato que x6n.1 fijo y el build ya valida implicitamente al escanear content.

Verificacion post-fix: just ci exit 0 (7 suites).

