---
reviews: 2026-12-09-green-x6n-2-scripts-build-sh-gana-html-escape-no.md
verdict: needs-work
severity: {critical: 0, high: 1, medium: 5, low: 6}
tags: [pipeline-run:tdd-ro5-2026-12-09-series-frontmatter-y-nav-parte-n-de-m, pipeline-step:ro5u-review]
---

# RO5U — x6n.2 (series en la página del post)

Lane review independiente (`subagent:series-nav:review`) sobre el diff completo
+ pasada propia. Todo verificado ejecutando builds en fixtures reales.

## Critical
Ninguno. Sin pérdida de datos, sin escape roto y con el HTML de los posts sin
serie byte-idéntico a `HEAD` (verificado con `git archive HEAD` + `diff -r`).

## High
**H1 — `printf '%06d'` interpreta `series_order` como octal**
`scripts/build.sh`. `series_order: 08` → `printf: 08: invalid octal number` y el
build falla con un mensaje que culpa a un "hueco"; `series_order: 010` se ordena
en silencio como 8. Fix aplicado: normalizar una vez con `order=$((10#$order))`
justo después de validar (y `-lt 1` sobre el número normalizado).

## Medium
**M1 — El duplicado se detectaba sobre el string crudo**: `1` y `01` eran claves
distintas y el error hablaba de "hueco". Resuelto por la normalización de H1:
ahora es duplicado y nombra los dos archivos.
**M2 — La regla de contigüidad 1..M no estaba en el contrato** y rompía contenido
válido (p. ej. `series_order: 10, 20, 30`, convención Hugo). Eliminada: la
numeración visible es posicional, así que un hueco (1, 3) da "Parte 1 de 2" y
"Parte 2 de 2", sin "Parte 3 de 2".
**M3 — El centinela `0` no evitaba el corrimiento de campos con `date` vacío**
(`read` con IFS=tab colapsa vacíos): un post de serie sin fecha se construía con
exit 0 y sin bloque. Fix: `series_prepare` valida fecha con el mismo mensaje que
`build_feed` ("post sin fecha: <archivo>").
**M4 — `series: label` colisionaba con la clave reservada `series-label`**: el
título visible salía "Serie de posts". Fix: `label` rechazado como id con
mensaje explícito.
**M5 — El criterio estrella (HTML idéntico sin serie) no tenía test**: sólo se
assertaba la ausencia de `class="series-nav"`. Fix: el test falla si aparece una
línea en blanco después de `</header>`.

## Low
**L1** `render_template` sustituye en pasadas sucesivas (un valor con
`{{otra-clave}}` se expande) → diferido a `microdancing-837` (toca código
compartido con índice y feed). **L2** claves 2 y 3 del `sort` son inejercitables
con series_order único → documentado en el código, se mantienen porque el
contrato las nombra. **L3** `build.sh post <archivo> en` contradecía el
directorio → ahora falla con mensaje. **L4** faltaban casos `08`/`010`/`1`+`01`
en el test → agregados. **L5** aserciones con regex laxa → `grep -F` y patrones
anclados. **L6** el test de título custom mutaba las plantillas compartidas →
copia `TPL4`.

## Verificado OK
`just test-series` y `just ci` verdes; aislamiento con `mktemp -d`; contraste
`.series-part` (5.78:1 claro / 6.02:1 oscuro, AA); `test_a11y.sh` y
`test_feed.sh` intactos; sin dependencias nuevas; `rel=prev/next` sólo en los
extremos que existen; conteo por idioma; escapado de título y de atributos.

