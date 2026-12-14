#!/usr/bin/env bash
# Valida el scaffold de posts: `just new` (posicional, con serie) y `just list`.
# Corre aislado: CONTENT_DIR y OUTPUT_DIR apuntan a un mktemp -d, así que nunca
# toca content/posts real (el contrato que ya respeta scripts/build.sh).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() {
    echo "FAIL: $*" >&2
    exit 1
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export CONTENT_DIR="${TMP}/content/posts"
export OUTPUT_DIR="${TMP}/public"

# Red de seguridad: el fixture vive fuera del repo.
case "$CONTENT_DIR" in
    "${TMP}"/*) ;;
    *) fail "CONTENT_DIR no apunta al fixture temporal: $CONTENT_DIR" ;;
esac

# Imprime el frontmatter YAML de un post (sin los delimitadores ---).
frontmatter() {
    python3 - "$1" <<'PY'
import re, sys
text = open(sys.argv[1], encoding="utf-8").read()
m = re.match(r"^---\n(.*?)\n---\n", text, re.S)
print(m.group(1) if m else "__NO_FRONTMATTER__")
PY
}

# Busca el post creado y lo deja en $POST_FILE; falla si no hay exactamente uno.
find_post() {
    local lang="$1" slug="$2"
    local -a hits
    shopt -s nullglob
    hits=("${CONTENT_DIR}/${lang}"/????-??-??-"${slug}".md)
    shopt -u nullglob
    [ "${#hits[@]}" -eq 1 ] \
        || fail "se esperaba 1 post ${lang}/YYYY-MM-DD-${slug}.md, hay ${#hits[@]}: ${hits[*]:-ninguno}"
    POST_FILE="${hits[0]}"
}

# --- 0. El justfile honra el mismo contrato de entorno que scripts/build.sh ---
[ "$(just --evaluate content_dir)" = "$CONTENT_DIR" ] \
    || fail "el justfile no honra CONTENT_DIR"
[ "$(just --evaluate output_dir)" = "$OUTPUT_DIR" ] \
    || fail "el justfile no honra OUTPUT_DIR"

# --- 1. just new escribe en content/posts/<lang>/ con fecha, lang y título ---
just new es probe > "${TMP}/new-es.log" 2>&1 \
    || fail "just new es probe falló: $(cat "${TMP}/new-es.log")"

find_post es probe
PROBE_FILE="$POST_FILE"
header="$(frontmatter "$PROBE_FILE")"

grep -qx 'title: "Probe"' <<< "$header" || fail "title inesperado: $(grep '^title:' <<< "$header")"
grep -qx "date: $(basename "$PROBE_FILE" | cut -c1-10)" <<< "$header" \
    || fail "date: no coincide con el prefijo del archivo"
grep -qx 'lang: es' <<< "$header" || fail "falta lang: es"
grep -qx '# Probe' "$PROBE_FILE" || fail "falta el H1 del cuerpo"
[ ! -e "${CONTENT_DIR}/probe.md" ] \
    || fail "just new escribió fuera de content/posts/<lang>/"

# --- 2. El post creado llega al build ---------------------------------------
just build > "${TMP}/build.log" 2>&1 \
    || fail "just build falló: $(tail -5 "${TMP}/build.log")"

[ -f "${OUTPUT_DIR}/es/posts/probe.html" ] \
    || fail "falta ${OUTPUT_DIR}/es/posts/probe.html (el post scaffoldeado no llegó al sitio)"
grep -qi "probe" "${OUTPUT_DIR}/es/index.html" \
    || fail "el post no aparece en ${OUTPUT_DIR}/es/index.html"

# --- 3. just list: sin argumento (ambos idiomas) y con idioma --------------
just new en guide > "${TMP}/new-en.log" 2>&1 \
    || fail "just new en guide falló: $(cat "${TMP}/new-en.log")"

all_out="$(just list)"
grep -q "es/.*probe" <<< "$all_out" || fail "just list no muestra el post de es: ${all_out}"
grep -q "en/.*guide" <<< "$all_out" || fail "just list no muestra el post de en: ${all_out}"

es_out="$(just list es)"
grep -q "es/.*probe" <<< "$es_out" || fail "just list es no muestra el post de es: ${es_out}"
! grep -q "guide" <<< "$es_out" || fail "just list es muestra posts de en: ${es_out}"

en_out="$(just list en)"
grep -q "en/.*guide" <<< "$en_out" || fail "just list en no muestra el post de en: ${en_out}"
! grep -q "probe" <<< "$en_out" || fail "just list en muestra posts de es: ${en_out}"

# --- 4. Slug existente: falla sin sobreescribir ----------------------------
before="$(cksum < "$PROBE_FILE")"
count_before="$(find "${CONTENT_DIR}/es" -name '*.md' | wc -l)"

if just new es probe > "${TMP}/dup.log" 2>&1; then
    fail "just new sobre un slug existente debió fallar"
fi
grep -qi "existe\|already" "${TMP}/dup.log" \
    || fail "el error del slug duplicado no es claro: $(cat "${TMP}/dup.log")"

[ "$before" = "$(cksum < "$PROBE_FILE")" ] || fail "just new sobreescribió el post existente"
[ "$count_before" = "$(find "${CONTENT_DIR}/es" -name '*.md' | wc -l)" ] \
    || fail "just new duplicó el post existente"

# Un post "legacy" plano (sin prefijo de fecha) también debe bloquear el slug.
printf -- '---\ntitle: "Viejo"\n---\n' > "${CONTENT_DIR}/es/old-slug.md"
if just new es old-slug > "${TMP}/dup-legacy.log" 2>&1; then
    fail "just new ignoró un post legacy con el mismo slug"
fi
rm -f "${CONTENT_DIR}/es/old-slug.md"  # centinela: los builds siguientes lo rechazarían

# --- 5. Validaciones de entrada: fallan claro y sin escribir --------------
assert_rejects() {  # <descripción> <patrón esperado en el error> <args...>
    local label="$1" pattern="$2"
    shift 2
    local log="${TMP}/reject-${label}.log"
    if just new "$@" > "$log" 2>&1; then
        fail "just new $* debió fallar ($label)"
    fi
    grep -q "$pattern" "$log" \
        || fail "error poco claro para '$label': $(cat "$log")"
}

counts() { find "${CONTENT_DIR}" -name '*.md' | wc -l; }

files_before="$(counts)"
assert_rejects idioma 'idioma inválido' fr probe
assert_rejects slug-vacio 'slug inválido' es ""
assert_rejects slug-espacios 'slug inválido' es "hello world"
assert_rejects slug-pathtraversal 'slug inválido' es "../../evil"
assert_rejects series-sin-order 'series y order' es s1 serie-x
assert_rejects order-sin-series 'series y order' es s2 "" 1
assert_rejects order-invalido 'entero >= 1' es s3 serie-x 0
assert_rejects series-invalida 'series inválida' es s4 "serie: x" 1
[ "$files_before" = "$(counts)" ] || fail "una entrada inválida creó archivos"

# --- 6. Los argumentos no se interpretan como código ----------------------
sentinel="${TMP}/pwned"
if just new es "bug\$(touch ${sentinel})" > "${TMP}/inject.log" 2>&1; then
    fail "just new aceptó un slug con sustitución de comandos"
fi
[ ! -e "$sentinel" ] || fail "inyección de comandos: se ejecutó touch"

# --- 7. Serie: parámetros posicionales, sin flags -------------------------
just new es serie-demo serie-resonant-coding 2 > "${TMP}/series.log" 2>&1 \
    || fail "just new es serie-demo serie-resonant-coding 2 falló: $(cat "${TMP}/series.log")"

find_post es serie-demo
header="$(frontmatter "$POST_FILE")"
grep -qx 'series: serie-resonant-coding' <<< "$header" || fail "falta series: serie-resonant-coding"
grep -qx 'series_order: 2' <<< "$header" || fail "falta series_order: 2"

# --- 8. Sin recetas muertas: el flujo de borradores no vive en el justfile --
# Decisión x6n.6 (opción 2): no hay directorio drafts/ ni receta de publicación;
# los borradores se escriben directo en content/posts/<lang>/ (rama o PR).
if just --list 2>/dev/null | sed 's/^[[:space:]]*//' \
    | grep -Eq '^(publish|drafts)([[:space:]]|$)'; then
    fail "el justfile todavía tiene las recetas publish/drafts"
fi
grep -q "drafts/" justfile \
    && fail "el justfile todavía referencia drafts/"
grep -q "^## Borradores" README.md \
    || fail "el README no documenta el flujo de borradores"

# --- 9. just preview abre la ruta que el build emite ------------------------
# El build emite ${OUTPUT_DIR}/<lang>/posts/<slug>.html (sin fecha, con idioma,
# build.sh build_post). preview debe resolver exactamente esa ruta. Usamos
# fakes de xdg-open/open en PATH que registran su argv, así el test es
# determinista y no abre un navegador de verdad.
fakebin="${TMP}/fakebin"
mkdir -p "$fakebin"
make_fake() {  # <tool> <exit-code> ; registra su argv y termina con <exit-code>
    cat > "${fakebin}/$1" <<FAKE
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "${TMP}/$1.log"
exit $2
FAKE
    chmod +x "${fakebin}/$1"
}
expected="${OUTPUT_DIR}/es/posts/probe.html"
run_preview() {  # <xdg_exit> <open_exit> ; deja stdout del recipe en stdout
    make_fake xdg-open "$1"
    make_fake open "$2"
    rm -f "${TMP}/xdg-open.log" "${TMP}/open.log"
    PATH="${fakebin}:${PATH}" just preview "$PROBE_FILE"
}

# 9a. xdg-open disponible: recibe la ruta correcta del build.
out9a="$(run_preview 0 0)" || fail "just preview falló con xdg-open sano"
[ "$(cat "${TMP}/xdg-open.log")" = "$expected" ] \
    || fail "preview abrió '$(cat "${TMP}/xdg-open.log")' en vez de $expected"
[ ! -e "${TMP}/open.log" ] || fail "preview llamó a open con xdg-open sano"
! grep -q "Abre manualmente:" <<< "$out9a" \
    || fail "preview con xdg-open sano pidió abrir a mano: $out9a"

# 9b. sin xdg-open: cae a open con la misma ruta.
out9b="$(run_preview 1 0)" || fail "just preview falló en el fallback a open"
[ "$(cat "${TMP}/open.log")" = "$expected" ] \
    || fail "el fallback open abrió '$(cat "${TMP}/open.log")' en vez de $expected"
! grep -q "Abre manualmente:" <<< "$out9b" \
    || fail "preview con fallback open pidió abrir a mano: $out9b"

# 9c. sin ninguno (CI headless): imprime la ruta para abrir a mano.
out9c="$(run_preview 1 1)" || fail "just preview falló sin openers"
grep -F "Abre manualmente: $expected" <<< "$out9c" \
    || fail "el mensaje manual no muestra $expected: $out9c"

# 9d. ruta fuera de content/posts/<lang>/: falla claro (no abre una ruta
# inventada en silencio). Same validation que build.sh post.
make_fake xdg-open 0
rm -f "${TMP}/xdg-open.log" "${TMP}/open.log"
if out9d="$(PATH="${fakebin}:${PATH}" just preview "${CONTENT_DIR}/probe.md" 2>&1)"; then
    fail "preview aceptó una ruta sin idioma: $out9d"
fi
grep -qi "no se pudo determinar el idioma" <<< "$out9d" \
    || fail "el error de idioma no es claro: $out9d"
[ ! -e "${TMP}/xdg-open.log" ] || fail "preview abrió algo con idioma inválido"

echo "Scaffold OK"
