#!/usr/bin/env bash
# Valida el soporte de series en la página del post: frontmatter series/
# series_order, validación del build y el bloque "Parte N de M" por idioma.
# Corre aislado: CONTENT_DIR/OUTPUT_DIR/TEMPLATE_DIR apuntan a un mktemp -d.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Copia de las plantillas: algunos casos agregan claves series-<id> al metadata.
TPL="${TMP}/templates"
cp -R "${ROOT}/templates" "$TPL"

# mkpost <dir> <lang> <slug> <title> [series] [order] [date]
mkpost() {
    local dir="$1" lang="$2" slug="$3" title="$4"
    local series="${5-}" order="${6-}" date="${7:-2026-01-01}"
    mkdir -p "${dir}/content/${lang}"
    {
        printf '%s\n' "---" "title: \"${title}\"" "date: ${date}" "lang: ${lang}"
        if [ -n "$series" ]; then
            printf '%s\n' "series: ${series}"
            [ -n "$order" ] && printf '%s\n' "series_order: ${order}"
        fi
        printf '%s\n' "---" "" "Contenido."
    } > "${dir}/content/${lang}/${date}-${slug}.md"
}

# build <dir> -> código de salida del build (el log queda en <dir>/build.log)
build() {
    local dir="$1"
    CONTENT_DIR="${dir}/content" OUTPUT_DIR="${dir}/public" TEMPLATE_DIR="$TPL" \
        ./scripts/build.sh build > "${dir}/build.log" 2>&1
}

# expect_build_fails <dir> <patrón en el error> <descripción>
expect_build_fails() {
    local dir="$1" pattern="$2" label="$3"
    if build "$dir"; then
        fail "el build debió fallar: ${label}"
    fi
    grep -qi "$pattern" "${dir}/build.log" \
        || fail "error sin '${pattern}' para '${label}': $(cat "${dir}/build.log")"
}

# nav <archivo html>: imprime aria-label, texto y hrefs del bloque de serie.
nav_info() {
    python3 - "$1" <<'PY'
import re, sys

html = open(sys.argv[1], encoding="utf-8").read()
m = re.search(r'<nav class="series-nav"[^>]*>.*?</nav>', html, re.S)
if not m:
    print("NO_NAV")
    sys.exit(0)
block = m.group(0)
label = re.search(r'aria-label="([^"]*)"', block)
text = re.sub(r"\s+", " ", " ".join(re.findall(r">([^<>]+)<", block)))
hrefs = re.findall(r'href="([^"]+)"', block)
print(label.group(1) if label else "NO_ARIA_LABEL")
print(text.strip())
print(" ".join(hrefs))
PY
}

expect_nav() {
    local dir="$1" lang="$2" slug="$3" label="$4" part="$5" hrefs="$6"
    local file="${dir}/public/${lang}/posts/${slug}.html"
    [ -f "$file" ] || fail "falta ${lang}/posts/${slug}.html"
    local got
    got="$(nav_info "$file")"
    [ "$got" != "NO_NAV" ] || fail "${lang}/posts/${slug}.html: no hay bloque de serie"
    [ "$(sed -n 1p <<< "$got")" = "$label" ] \
        || fail "${lang}/${slug}: aria-label inesperado: $(sed -n 1p <<< "$got")"
    grep -Fqi "$part" <(sed -n 2p <<< "$got") \
        || fail "${lang}/${slug}: falta '${part}' en: $(sed -n 2p <<< "$got")"
    if [ -n "$hrefs" ]; then
        for href in $hrefs; do
            grep -Fq "$href" <(sed -n 3p <<< "$got") \
                || fail "${lang}/${slug}: falta el enlace ${href} en: $(sed -n 3p <<< "$got")"
        done
    else
        [ -z "$(sed -n 3p <<< "$got")" ] \
            || fail "${lang}/${slug}: no debía tener enlaces a vecinos: $(sed -n 3p <<< "$got")"
    fi
}

# --- 1. Serie de 2 partes en es: conteo, vecinos y aria-label --------------
D1="${TMP}/dos-partes"
mkpost "$D1" es parte-uno "Parte Uno" demo-serie 1 2026-01-01
mkpost "$D1" es parte-dos "Parte Dos" demo-serie 2 2026-01-02
build "$D1" || fail "el build falló con una serie válida: $(cat "${D1}/build.log")"

expect_nav "$D1" es parte-uno "Serie de posts" "Parte 1 de 2" "../posts/parte-dos.html"
expect_nav "$D1" es parte-dos "Serie de posts" "Parte 2 de 2" "../posts/parte-uno.html"

# Los enlaces relativos apuntan a archivos que existen en la salida.
for slug in parte-uno parte-dos; do
    [ -f "${D1}/public/es/posts/${slug}.html" ] || fail "falta ${slug}.html"
done

# --- 2. La parte 1 no enlaza hacia atrás; la 2 no enlaza hacia adelante ----
[ "$(nav_info "${D1}/public/es/posts/parte-uno.html" | sed -n 3p)" = "../posts/parte-dos.html" ] \
    || fail "la parte 1 debe tener sólo el enlace a la parte 2"
[ "$(nav_info "${D1}/public/es/posts/parte-dos.html" | sed -n 3p)" = "../posts/parte-uno.html" ] \
    || fail "la parte 2 debe tener sólo el enlace a la parte 1"

# --- 3. Serie de una sola parte en en: "Part 1 of 1", sin vecinos --------
D2="${TMP}/una-parte"
mkpost "$D2" en only-part "Only Part" solo-serie "" 2026-01-03
mkpost "$D2" en standalone "Standalone" "" "" 2026-01-04
build "$D2" || fail "el build falló con una serie de una parte: $(cat "${D2}/build.log")"
expect_nav "$D2" en only-part "Post series" "Part 1 of 1" ""

# Post sin series: ningún bloque de serie en el HTML.
grep -q 'class="series-nav"' "${D2}/public/en/posts/standalone.html" \
    && fail "un post sin series no debe renderizar el bloque de serie"
# Pass-to-pass: sin serie el HTML no cambia, ni siquiera en espacios.
blank_after_header="$(awk '/<\/header>/{getline nxt; if (nxt ~ /^[[:space:]]*$/) print "BLANK"; exit}' \
    "${D2}/public/en/posts/standalone.html")"
[ -z "$blank_after_header" ] \
    || fail "un post sin serie agregó una línea en blanco después de </header>"

# --- 4. Serie presente sólo en es: conteo independiente por idioma -------
D3="${TMP}/solo-es"
mkpost "$D3" es primera "Primera" compartida 1 2026-01-01
mkpost "$D3" es segunda "Segunda" compartida 2 2026-01-02
mkpost "$D3" en lone "Lone" compartida 1 2026-01-05
build "$D3" || fail "el build falló con serie sólo en es: $(cat "${D3}/build.log")"
expect_nav "$D3" es primera "Serie de posts" "Parte 1 de 2" "../posts/segunda.html"
expect_nav "$D3" en lone "Post series" "Part 1 of 1" ""
# Sin clave series-<id>, el título visible se deriva del id capitalizado.
grep -q "Compartida" "${D3}/public/en/posts/lone.html" \
    || fail "el título de la serie no se derivó del id (fallback)"
[ "$(nav_info "${D3}/public/en/posts/lone.html" | sed -n 3p)" = "" ] \
    || fail "en no debe enlazar a partes que no existen en en"

# --- 5. Título de la serie desde series-<id>, y escapado ------------------
D4="${TMP}/titulo"
TPL4="${TMP}/templates-titulo"
cp -R "$TPL" "$TPL4"
printf '%s\n' 'series-demo-serie: "Serie & <Demo>"' >> "${TPL4}/metadata-es.yaml"
mkpost "$D4" es uno "Uno & <Dos>" demo-serie 1 2026-01-01
mkpost "$D4" es dos "Dos" demo-serie 2 2026-01-02
CONTENT_DIR="${D4}/content" OUTPUT_DIR="${D4}/public" TEMPLATE_DIR="$TPL4" \
    ./scripts/build.sh build > "${D4}/build.log" 2>&1 \
    || fail "el build falló con título de serie custom: $(cat "${D4}/build.log")"

uno_html="$(cat "${D4}/public/es/posts/uno.html")"
grep -q "Serie &amp; &lt;Demo&gt;" <<< "$uno_html" \
    || fail "el título de la serie no se escapó como nodo de texto"
grep -q "Serie & <Demo>" <<< "$uno_html" \
    && fail "el título de la serie se renderizó sin escapar"


# --- 6. Validación: series con formato inválido --------------------------
for bad in "Serie Con Espacios" "resonant coding" "resonant--coding"; do
    dir="${TMP}/malo-$(tr -c 'a-z0-9' '-' <<< "$bad")"
    mkpost "$dir" es roto "Roto" "$bad" 1 2026-01-01
    expect_build_fails "$dir" "series inválida.*kebab-case" "series inválido '${bad}'"
    grep -q "roto.md" "${dir}/build.log" \
        || fail "el error de series inválido no nombra el archivo: $(cat "${dir}/build.log")"
done

# --- 7. Falta series_order con 2+ partes --------------------------------
D5="${TMP}/sin-order"
mkpost "$D5" es con-order "Con Order" media-serie 1 2026-01-01
mkpost "$D5" es sin-order "Sin Order" media-serie "" 2026-01-02
expect_build_fails "$D5" "series_order" "una parte sin series_order"
grep -q "media-serie" "${D5}/build.log" || fail "el error no nombra la serie"
grep -q "sin-order.md" "${D5}/build.log" || fail "el error no nombra el archivo sin order"

# --- 8. series_order duplicado -----------------------------------------
D6="${TMP}/duplicado"
mkpost "$D6" es dup-uno "Dup Uno" dup-serie 1 2026-01-01
mkpost "$D6" es dup-dos "Dup Dos" dup-serie 1 2026-01-02
expect_build_fails "$D6" "duplicad" "series_order duplicado"
grep -q "dup-uno.md" "${D6}/build.log" && grep -q "dup-dos.md" "${D6}/build.log" \
    || fail "el error no nombra los dos archivos: $(cat "${D6}/build.log")"

# --- 9. series_order no entero o < 1 -----------------------------------
for bad_order in "dos" "0" "-1"; do
    dir="${TMP}/order-$(tr -c 'a-z0-9' '-' <<< "$bad_order")"
    mkpost "$dir" es raro "Raro" orden-serie "$bad_order" 2026-01-01
    expect_build_fails "$dir" "series_order" "series_order '${bad_order}'"
done

# --- 10. series_order con ceros a la izquierda no es octal ---------------
D7="${TMP}/ceros"
mkpost "$D7" es c-uno "C Uno" ceros-serie 01 2026-01-01
mkpost "$D7" es c-ocho "C Ocho" ceros-serie 08 2026-01-02
build "$D7" || fail "series_order con cero a la izquierda rompió el build: $(cat "${D7}/build.log")"
expect_nav "$D7" es c-uno "Serie de posts" "Parte 1 de 2" "../posts/c-ocho.html"
expect_nav "$D7" es c-ocho "Serie de posts" "Parte 2 de 2" "../posts/c-uno.html"

D8="${TMP}/orden-10"
mkpost "$D8" es diez "Diez" orden10 010 2026-01-10
mkpost "$D8" es nueve "Nueve" orden10 9 2026-01-09
build "$D8" || fail "series_order 010 rompió el build: $(cat "${D8}/build.log")"
expect_nav "$D8" es nueve "Serie de posts" "Parte 1 de 2" "../posts/diez.html"
expect_nav "$D8" es diez "Serie de posts" "Parte 2 de 2" "../posts/nueve.html"

# 1 y 01 son el mismo número: duplicado, nombrando los dos archivos.
D9="${TMP}/dup-ceros"
mkpost "$D9" es d-uno "D Uno" dupceros 1 2026-01-01
mkpost "$D9" es d-otro "D Otro" dupceros 01 2026-01-02
expect_build_fails "$D9" "duplicad" "series_order 1 y 01"
grep -q "d-uno.md" "${D9}/build.log" && grep -q "d-otro.md" "${D9}/build.log" \
    || fail "el error de duplicado no nombra los dos archivos: $(cat "${D9}/build.log")"

# Huecos (1, 3) son válidos: la numeración visible es posicional (1 y 2 de 2).
D10="${TMP}/hueco"
mkpost "$D10" es h-uno "H Uno" hueco-serie 1 2026-01-01
mkpost "$D10" es h-tres "H Tres" hueco-serie 3 2026-01-03
build "$D10" || fail "los huecos en series_order debían ser válidos: $(cat "${D10}/build.log")"
expect_nav "$D10" es h-uno "Serie de posts" "Parte 1 de 2" "../posts/h-tres.html"
expect_nav "$D10" es h-tres "Serie de posts" "Parte 2 de 2" "../posts/h-uno.html"

# Una sola parte con series_order != 1: la numeración es posicional (1 de 1).
# Documenta el caso "la parte 2 se publicó primero / sólo en este idioma".
D12="${TMP}/una-con-order"
mkpost "$D12" es solo-dos "Solo Dos" parcial 5 2026-01-05
build "$D12" || fail "una parte con order 5 debía construir: $(cat "${D12}/build.log")"
expect_nav "$D12" es solo-dos "Serie de posts" "Parte 1 de 1" ""

# Espacios finales en series_order no rompen ni desordenan.
D13="${TMP}/espacios"
mkpost "$D13" es e-uno "E Uno" esp 1 2026-01-01
printf -- '---\ntitle: "E Dos"\ndate: 2026-01-02\nlang: es\nseries: esp\nseries_order: 2 \n---\n\nContenido.\n' \
    > "${D13}/content/es/2026-01-02-e-dos.md"
build "$D13" || fail "series_order con espacio final rompió el build: $(cat "${D13}/build.log")"
expect_nav "$D13" es e-dos "Serie de posts" "Parte 2 de 2" "../posts/e-uno.html"

# El id 'label' colisiona con la clave reservada series-label.
D11="${TMP}/label"
mkpost "$D11" es l-uno "L Uno" label 1 2026-01-01
expect_build_fails "$D11" "label.*reservada" "id de serie 'label'"

# --- 11. `build.sh post <archivo>` (sin idioma) mantiene el bloque --------
D8="${TMP}/un-post"
mkpost "$D8" es p-uno "P Uno" un-post 1 2026-01-01
mkpost "$D8" es p-dos "P Dos" un-post 2 2026-01-02
tmp_out="${D8}/public"
CONTENT_DIR="${D8}/content" OUTPUT_DIR="$tmp_out" TEMPLATE_DIR="$TPL" \
    ./scripts/build.sh post "${D8}/content/es/2026-01-01-p-uno.md" > "${D8}/post.log" 2>&1 \
    || fail "build.sh post falló sin idioma: $(cat "${D8}/post.log")"
expect_nav "$D8" es p-uno "Serie de posts" "Parte 1 de 2" "../posts/p-dos.html"
[ "$(grep -c 'class="series-nav"' "${D8}/public/es/posts/p-uno.html")" = "1" ] \
    || fail "el bloque de serie apareció más de una vez"

# --- 12. La tarjeta del índice muestra el nombre de la serie (texto plano) --
# card_info <html>: imprime por tarjeta: enlaces, <h2>, series-tag (o NONE).
card_info() {
    python3 - "$1" <<'PY'
import re, sys

html = open(sys.argv[1], encoding="utf-8").read()
for card in re.findall(r'<li class="post-card">.*?</li>', html, re.S):
    links = re.findall(r'<a\b[^>]*>', card)
    h2 = re.search(r'<h2>(.*?)</h2>', card, re.S)
    tag = re.search(r'<p class="series-tag">(.*?)</p>', card, re.S)
    print(len(links))
    print((h2.group(1) if h2 else "NO_H2").strip())
    print(tag.group(1).strip() if tag else "NONE")
PY
}

idx_html="${D1}/public/es/index.html"
got="$(card_info "$idx_html")"
# Dos tarjetas (parte-uno y parte-dos), cada una con su etiqueta de serie.
[ "$(grep -c 'Demo Serie' <<< "$got")" = "2" ] \
    || fail "el índice de es no muestra la serie en las 2 tarjetas: $got"
# La etiqueta es texto plano: el contenido interno es exactamente el título.
grep -Fxq 'Demo Serie' <<< "$got" \
    || fail "la etiqueta de serie en la tarjeta no es el texto plano 'Demo Serie': $got"
# Cada tarjeta sigue con exactamente 1 enlace (el título).
nlinks="$(sed -n '1~3p' <<< "$got" | sort -u)"
[ "$nlinks" = "1" ] || fail "las tarjetas con serie deben tener 1 enlace, hay: $nlinks"

# Idioma en: la serie de D3 vive sólo en es; la tarjeta de en/lone (serie de
# una parte) muestra su etiqueta derivada y la tarjeta de standalone (sin
# serie) no lleva etiqueta.
idx_en="${D3}/public/en/index.html"
grep -q '<p class="series-tag">Compartida</p>' "$idx_en" \
    || fail "el índice de en no muestra la etiqueta derivada de la serie: $(card_info "$idx_en")"
python3 - "${D2}/public/en/index.html" <<'PY' || fail "la tarjeta de un post sin serie no debe llevar etiqueta"
import re, sys

html = open(sys.argv[1], encoding="utf-8").read()
cards = re.findall(r'<li class="post-card">.*?</li>', html, re.S)
standalone = [c for c in cards if '>Standalone</a>' in c]
assert standalone, "no se encontró la tarjeta de standalone"
assert 'series-tag' not in standalone[0], "la tarjeta sin serie lleva etiqueta"
PY

# --- 13. Página de serie por idioma: public/<lang>/series/<id>.html --------
# series_page_checks <dir> <lang> <id> <titulo> <slug1> <slug2...>
series_page_checks() {
    local dir="$1" lang="$2" id="$3" titulo="$4"
    shift 4
    local file="${dir}/public/${lang}/series/${id}.html"
    [ -f "$file" ] || fail "falta ${lang}/series/${id}.html"
    local html
    html="$(cat "$file")"
    # Un solo <h1>, visible (sin visually-hidden), con el nombre de la serie.
    [ "$(grep -c '<h1' <<< "$html")" = "1" ] || fail "${lang}/series/${id}: se esperaba 1 <h1>"
    grep -q '<h1 class="visually-hidden"' <<< "$html" \
        && fail "${lang}/series/${id}: el h1 de la serie debe ser visible"
    grep -q "<h1>${titulo}</h1>" <<< "$html" \
        || fail "${lang}/series/${id}: el h1 no es el nombre de la serie"
    # A11y heredada del template + metadescripción con contenido.
    grep -q '<nav aria-label=' <<< "$html" || fail "${lang}/series/${id}: nav sin aria-label"
    grep -q 'class="skip-link" href="#main"' <<< "$html" \
        || fail "${lang}/series/${id}: falta el skip link"
    grep -Eq '<meta name="description" content=".{10,}"' <<< "$html" \
        || fail "${lang}/series/${id}: metadescripción vacía o corta"
    # Profundidad /lang/series/: assets con ../../
    grep -q 'href="../../assets/style.css"' <<< "$html" \
        || fail "${lang}/series/${id}: el css no usa ../../assets/style.css"
    # <title> con el nombre de la serie.
    grep -q "<title>${titulo}" <<< "$html" \
        || fail "${lang}/series/${id}: el <title> no menciona la serie"
    # Una tarjeta por parte, en orden, formato del índice, enlace ../posts/.
    local -a cards
    mapfile -t cards < <(grep -o '<li class="post-card">.*</li>' <<< "$html" | tr '\n' '\034' \
        | sed 's/\034$/\n/' | tr '\034' '\n')
    [ "${#cards[@]}" = "$#" ] \
        || fail "${lang}/series/${id}: se esperaban $# tarjetas y hay ${#cards[@]}"
    local i=1
    for slug in "$@"; do
        local card="${cards[$((i - 1))]}" href
        href="../posts/${slug}.html"
        grep -q "href=\"${href}\"" <<< "$card" \
            || fail "${lang}/series/${id}: la tarjeta $i no enlaza ${href}: ${card:0:120}"
        [ "$(grep -c '<a' <<< "$card")" = "1" ] \
            || fail "${lang}/series/${id}: la tarjeta $i tiene más de un enlace"
        grep -q '<time datetime="20' <<< "$card" \
            || fail "${lang}/series/${id}: la tarjeta $i no usa <time datetime>"
        grep -q 'class="summary"' <<< "$card" \
            || fail "${lang}/series/${id}: la tarjeta $i no tiene extracto"
        i=$((i + 1))
    done
    # El orden de los enlaces en el HTML respeta series_order.
    local first="$(grep -o '../posts/[a-z0-9-]*\.html' <<< "$html" | head -1)"
    [ "$first" = "../posts/$1.html" ] \
        || fail "${lang}/series/${id}: la primera parte no es $1 (es ${first})"
}

series_page_checks "$D1" es demo-serie "Demo Serie" parte-uno parte-dos
series_page_checks "$D2" en solo-serie "Solo Serie" only-part
series_page_checks "$D3" es compartida "Compartida" primera segunda
series_page_checks "$D3" en compartida "Compartida" lone
series_page_checks "$D12" es parcial "Parcial" solo-dos
# Un post sin serie no genera página de serie.
[ ! -f "${D2}/public/en/series/standalone.html" ] \
    || fail "un post sin serie no debe tener página de serie"
# Pass-to-pass: el índice sigue byte-idéntico en su estructura (h1 oculto con
# el site-title, css con ../assets, <title> con site-title).
idx1="${D1}/public/es/index.html"
grep -q '<h1 class="visually-hidden">microdancing</h1>' "$idx1" \
    || fail "el índice cambió su h1 oculto al agregar páginas de serie"
grep -q 'href="../assets/style.css"' "$idx1" \
    || fail "el índice cambió la ruta del css"
grep -q '<title>microdancing</title>' "$idx1" \
    || fail "el índice cambió su <title>"

# --- 14. render_template es de una sola pasada (sin inyección) -------------
# Un valor insertado que contiene {{otra-clave}} NO debe expandirse en una
# pasada posterior: el texto reemplazado nunca se re-escanea (ticket 837).
D14="${TMP}/dir14"; mkdir -p "${D14}"
TPL14="${TMP}/templates-single-pass"
cp -R "$TPL" "$TPL14"
printf '%s\n' 'series-inyeccion: "Serie {{series-part}} X"' >> "${TPL14}/metadata-es.yaml"
mkpost "$D14" es uno "Uno" inyeccion 1 2026-01-01
mkpost "$D14" es dos "Dos" inyeccion 2 2026-01-02
CONTENT_DIR="${D14}/content" OUTPUT_DIR="${D14}/public" TEMPLATE_DIR="$TPL14" \
    ./scripts/build.sh build > "${D14}/build.log" 2>&1 \
    || fail "el build falló con marcador en el título de serie: $(tail -5 "${D14}/build.log")"

uno14="$(cat "${D14}/public/es/posts/uno.html")"
# 14a. El título viaja literal, sin expandir el marcador que contiene.
grep -q '<p class="series-name">Serie {{series-part}} X</p>' <<< "$uno14" \
    || fail "el título de serie no quedó literal: $(grep 'series-name' <<< "$uno14")"
# 14b. La etiqueta de parte aparece exactamente una vez (en series-part).
[ "$(grep -c 'Parte 1 de 2' <<< "$uno14")" = "1" ] \
    || fail "el marcador del título se expandió: 'Parte 1 de 2' aparece $(grep -c 'Parte 1 de 2' <<< "$uno14") veces"

# 14c. Un marcador desconocido en un valor queda literal (no se consume),
# incluso repetido en la misma línea (regression guard del while del escaneo).
D14B="${TMP}/dir14b"; mkdir -p "${D14B}"
TPL14B="${TMP}/templates-unknown"
cp -R "$TPL" "$TPL14B"
printf '%s\n' 'series-otra: "Serie {{no-existe}} y {{no-existe}} Y"' >> "${TPL14B}/metadata-es.yaml"
mkpost "$D14B" es uno "Uno" otra 1 2026-01-01
mkpost "$D14B" es dos "Dos" otra 2 2026-01-02
CONTENT_DIR="${D14B}/content" OUTPUT_DIR="${D14B}/public" TEMPLATE_DIR="$TPL14B" \
    ./scripts/build.sh build > "${D14B}/build.log" 2>&1 \
    || fail "el build falló con marcador desconocido: $(tail -5 "${D14B}/build.log")"
grep -q 'Serie {{no-existe}} y {{no-existe}} Y' "${D14B}/public/es/posts/uno.html" \
    || fail "un marcador desconocido (repetido) no quedó literal: $(grep 'series-name' "${D14B}/public/es/posts/uno.html")"

# --- 15. Clave series: presente pero vacía falla el build (no se ignora) ---
# Un 'series:' sin valor (o 'series: ""') debe fallar claro: un typo en el id
# no puede salir del loop de series en silencio (ticket py7, EDGE-002).
expect_series_build_fails() {  # <dir> <linea-series> <descripcion>
    local dir="$1" series_line="$2" label="$3"
    mkdir -p "${dir}/content/es"
    { printf '%s\n' --- 'title: "Uno"' 'date: 2026-01-01' 'lang: es' "$series_line" --- '' 'Contenido.'
    } > "${dir}/content/es/2026-01-01-uno.md"
    if CONTENT_DIR="${dir}/content" OUTPUT_DIR="${dir}/public" TEMPLATE_DIR="$TPL" \
        ./scripts/build.sh build > "${dir}/build.log" 2>&1; then
        fail "el build debió fallar con ${label}"
    fi
    grep -F 'series vacía en' "${dir}/build.log" > /dev/null \
        || fail "el error de serie vacía no es claro: $(tail -3 "${dir}/build.log")"
    grep -qF "${dir}/content/es/2026-01-01-uno.md" "${dir}/build.log" \
        || fail "el error no nombra el archivo: $(tail -3 "${dir}/build.log")"
}

# 15a. 'series:' desnudo.
expect_series_build_fails "${TMP}/dir15a" 'series:' "'series:' sin valor"

# 15b. 'series: ""' con comillas vacías.
expect_series_build_fails "${TMP}/dir15b" 'series: ""' "'series: \"\"'"

# 15c. Control del falso positivo: una línea 'series:' SUELTA en el cuerpo
# (ejemplo YAML en un code fence) no es la clave — el post compila sin serie.
D15C="${TMP}/dir15c"; mkdir -p "${D15C}/content/es"
{
    printf '%s\n' --- 'title: "Uno"' 'date: 2026-01-01' 'lang: es' --- ''
    printf '%s\n' 'Ejemplo de frontmatter:' '' '```yaml' 'series: mi-serie' 'series:' '```' '' 'Cuerpo.'
} > "${D15C}/content/es/2026-01-01-uno.md"
CONTENT_DIR="${D15C}/content" OUTPUT_DIR="${D15C}/public" TEMPLATE_DIR="$TPL" \
    ./scripts/build.sh build > "${D15C}/build.log" 2>&1 \
    || fail "una mención de series: en el cuerpo rompió el build: $(tail -3 "${D15C}/build.log")"
grep -qF 'series vacía' "${D15C}/build.log" \
    && fail "falso positivo: 'series:' del cuerpo disparó 'series vacía'"

echo "Series OK"
