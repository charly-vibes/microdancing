---
tags: [pipeline-run:tdd-ro5-2026-12-09-series-frontmatter-y-nav-parte-n-de-m, pipeline-step:refactor]
---

REFACTOR x6n.2: series_link_html(lang, slug, n, rel) reemplaza los dos bloques casi identicos que armaban el <p class=series-neighbor> (mismo markup, mismo escape); sin cambio de comportamiento ni de HTML. Tester de green (lane test) reporto: (a) templates/series-nav.html faltaba en el diff (untracked) -> git add -N; (b) 'series_prepare "$3"' rompia build-post por set -u -> el subcomando post ahora deriva el idioma del path; (d) linea en blanco dentro del nav cuando no hay vecinos -> el token series-links quedo en la linea de series-part. Tests nuevos: seccion 11 de test_series corre 'build.sh post <archivo>' sin idioma; se asserta el fallback del titulo. (Nota: la entrada REFACTOR anterior quedo taggeada pipeline-step:green porque el run todavia estaba en green al registrarla.)
