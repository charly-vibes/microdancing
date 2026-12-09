---
tags: [pipeline-run:tdd-ro5-2026-12-09-series-frontmatter-y-nav-parte-n-de-m, pipeline-step:plan]
---

PLAN x6n.2.

Comportamiento: al construir cada idioma, el build agrupa los posts con series, valida y renderiza en la pagina del post un <nav aria-label=series-label> con el titulo de la serie, 'Parte N de M' y enlaces a las partes vecinas. Post sin series: HTML identico al actual (pass-to-pass: diff vacio en public/ para esos posts).

Implementacion (scripts/build.sh):
1. html_escape() para nodos de texto (& < >), junto a html_attr_escape.
2. series_prepare <lang>: recorre content/posts/<lang>/*.md; lee series y series_order con yaml_get; valida (id kebab-case; order entero >=1; 2+ posts exige order en todos; sin duplicados; contiguidad 1..M) con mensajes que nombran archivo y formato; agrupa por id, ordena por (order, date, slug) y llena arrays globales por 'lang|slug': N, M, titulo (series-<id> o id capitalizado), slug vecino anterior/siguiente; guarda series-label del metadata.
3. build_post lee esos arrays y pasa -V series-label/series-title/series-part/series-prev/series-next (+ texto de los enlaces vecinos).
4. build_all llama series_prepare por idioma antes de los posts; el subcomando 'post' tambien.
5. templates/post.html: bloque condicional $if(series-title)$ dentro del header del articulo (despues de las traducciones).
6. templates/metadata-{es,en}.yaml: series-label ('Serie de posts'/'Post series').
7. assets/style.css: .series-nav con colores existentes (contraste AA).
8. justfile: receta test-series + en ci.

Tests (scripts/test_series.sh, estilo test_feed.sh; fixtures en mktemp con CONTENT_DIR/OUTPUT_DIR y copia de templates para series-<id>):
- series invalido ('Serie Con Espacios', 'resonant coding', 'resonant--coding') -> build falla nombrando archivo y formato.
- 2+ posts, una parte sin order -> falla nombrando serie y archivos.
- order duplicado -> falla nombrando los dos archivos.
- order no entero o < 1 -> falla.
- serie de 1 parte sin order -> valido, 'Parte 1 de 1', sin enlaces a vecinos.
- serie solo en es -> es 'de 2' con vecino, en 'de 1' sin enlaces rotos.
- titulos con & y <> -> escapados en el texto del nav.
- aria-label de series-label + copy Parte N de M / Part N of M.
- post sin series -> sin bloque de serie.
- contiguidad (1,3) -> falla con mensaje (decision de borde).

Comando angosto: just test-series. Verificacion: just ci (con test-series agregado) + pass-to-pass: diff de public/ de posts sin series vacio.

Archivos: scripts/build.sh, scripts/test_series.sh (nuevo), templates/post.html, templates/metadata-{es,en}.yaml, templates/assets/style.css, justfile.
