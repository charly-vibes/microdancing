#!/usr/bin/env bash
set -euo pipefail

CONTENT_DIR="${CONTENT_DIR:-content/posts}"
OUTPUT_DIR="${OUTPUT_DIR:-public}"
TEMPLATE_DIR="${TEMPLATE_DIR:-templates}"
BASE_PATH="${BASE_PATH-/microdancing}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SITE_URL="${SITE_URL-}"
LANGUAGES=("es" "en")

# Lee un valor escalar de un archivo YAML plano (una clave por línea).
yaml_get() {
    local file="$1" key="$2"
    [ -f "$file" ] || return 0
    grep -m1 "^${key}:" "$file" 2>/dev/null \
        | sed 's/^[^:]*:[[:space:]]*//; s/^["'\'']//; s/["'\'']$//' \
        || true
}

# Escapa texto para un atributo HTML (además de & < >, escapa las comillas).
html_attr_escape() {
    local s="$1"
    s="${s//&/\&amp;}"
    s="${s//</\&lt;}"
    s="${s//>/\&gt;}"
    s="${s//\"/\&quot;}"
    printf '%s' "$s"
}

# Escapa texto para un nodo de texto HTML (no para atributos).
html_escape() {
    local s="$1"
    s="${s//&/\&amp;}"
    s="${s//</\&lt;}"
    s="${s//>/\&gt;}"
    printf '%s' "$s"
}

# Ojo: en bash 5.2+ el & de un reemplazo significa "el texto que coincidió",
# así que el & literal va escapado como \&.
xml_escape() {
    local s="$1"
    s="${s//&/\&amp;}"
    s="${s//</\&lt;}"
    s="${s//>/\&gt;}"
    s="${s//\"/\&quot;}"
    s="${s//\'/\&apos;}"
    printf '%s' "$s"
}

# Sustituye marcadores {{clave}} en una plantilla.
# Los valores viajan por el entorno: awk y sed interpretan & y \ como escapes,
# y un valor multilínea rompe el comando de sed. Los pares viajan indexados
# como K0/V0... (los keys llevan '-', no son nombres de env válidos).
#
# UNA sola pasada (ticket 837): el escaneo avanza left-to-right sobre el texto
# original y lo insertado por un valor queda en el buffer de salida, nunca se
# re-escanea — un valor que contiene {{otra-clave}} no se expande. Un marcador
# desconocido queda literal.
render_template() {
    local file="$1"
    shift
    local env_args=("RN=$#") i=0 pair
    for pair in "$@"; do
        env_args+=("K$i=${pair%%=*}" "V$i=${pair#*=}")
        i=$((i + 1))
    done
    env "${env_args[@]}" awk '
        BEGIN {
            for (n = 0; n < ENVIRON["RN"]; n++)
                MAP[ENVIRON["K" n]] = ENVIRON["V" n]
        }
        {
            line = $0; out = ""
            while ((i = index(line, "{{")) > 0) {
                j = index(substr(line, i), "}}")
                if (j == 0) { out = out line; line = ""; break }
                key = substr(line, i + 2, j - 3)
                if (key in MAP) {
                    out = out substr(line, 1, i - 1) MAP[key]
                    line = substr(line, i + j + 1)
                } else {
                    out = out substr(line, 1, i + 1)  # "{{" literal
                    line = substr(line, i + 2)
                }
            }
            print out line
        }
    ' <<< "$(cat "$file")"
}

# Abreviatura del día de la semana (RFC 822: Mon, Tue, ...) calculada sin depender
# de `date -d`, que no existe en BSD/macOS. Algoritmo de Zeller.
weekday_name() {
    local year="$1" month="$2" day="$3"
    # 10# evita que bash interprete "08" y "09" como octal.
    local yy=$((10#$year)) mm=$((10#$month)) dd=$((10#$day))
    if [ "$mm" -le 2 ]; then
        mm=$((mm + 12))
        yy=$((yy - 1))
    fi
    local k=$((yy % 100))
    local j=$((yy / 100))
    local h=$(( (dd + (13 * (mm + 1)) / 5 + k + k / 4 + j / 4 + 5 * j) % 7 ))
    local -a days=(Sat Sun Mon Tue Wed Thu Fri)
    printf '%s' "${days[$h]}"
}

# Convierte YYYY-MM-DD a RFC 822 (pubDate de RSS). Devuelve error si la fecha no es válida.
rfc822_date() {
    local d="$1"
    [[ "$d" =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]] || return 1
    local year="${BASH_REMATCH[1]}" month="${BASH_REMATCH[2]}" day="${BASH_REMATCH[3]}"
    local m=$((10#$month))
    local dd=$((10#$day))
    [ "$m" -ge 1 ] && [ "$m" -le 12 ] || return 1
    [ "$dd" -ge 1 ] && [ "$dd" -le 31 ] || return 1
    # Días reales del mes (con años bisiestos).
    local max_day
    case "$m" in
        1|3|5|7|8|10|12) max_day=31 ;;
        4|6|9|11) max_day=30 ;;
        2)
            if (( (year % 4 == 0 && year % 100 != 0) || year % 400 == 0 )); then
                max_day=29
            else
                max_day=28
            fi
            ;;
    esac
    [ "$dd" -le "$max_day" ] || return 1
    local -a months=(Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec)
    printf '%s, %02d %s %s 00:00:00 +0000' \
        "$(weekday_name "$year" "$m" "$dd")" "$dd" "${months[$((m - 1))]}" "$year"
}

# Momento actual en RFC 822 (portable: `date` sin -d funciona en GNU y BSD).
build_timestamp() {
    LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000"
}

# Resumen en texto plano de un post: primeras N palabras de prosa real.
# El filtrado (navegación de secciones, marcadores de progreso, H1 del título)
# vive en scripts/post_summary.py, que quita ELEMENTOS y no líneas: el texto
# que comparte línea con un marcador se conserva.
post_summary() {
    local post="$1" words="${2:-40}" title="${3-}"
    python3 "${SCRIPT_DIR}/post_summary.py" "$post" "$words" "$title"
}

# --- Series ---------------------------------------------------------------
# Estado del idioma que se está construyendo; lo llena series_prepare.
declare -A SERIES_N=() SERIES_M=() SERIES_TITLE=() SERIES_PREV=() SERIES_NEXT=()
declare -A SERIES_SLUGS=() SERIES_IDS=()
SERIES_LABEL=""

# Título visible de una serie: clave series-<id> del metadata o el id capitalizado.
series_title() {
    local lang="$1" id="$2" title
    title=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "series-${id}")
    if [ -z "$title" ]; then
        title=$(printf '%s\n' "$id" | tr '-' ' ' \
            | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2); print}')
    fi
    printf '%s' "$title"
}

# Copy del conteo e etiqueta de los enlaces vecinos, por idioma.
series_part_label() {
    if [ "$1" = "es" ]; then
        printf 'Parte %s de %s' "$2" "$3"
    else
        printf 'Part %s of %s' "$2" "$3"
    fi
}

series_neighbor_label() {
    if [ "$1" = "es" ]; then
        printf 'Parte %s' "$2"
    else
        printf 'Part %s' "$2"
    fi
}

# HTML de un enlace vecino (la URL es relativa a la página del post).
series_link_html() {
    local lang="$1" slug="$2" n="$3" rel="$4"
    printf '<p class="series-neighbor"><a href="../posts/%s.html" rel="%s">%s</a></p>' \
        "$slug" "$rel" "$(html_escape "$(series_neighbor_label "$lang" "$n")")"
}

# Carga en variables globales SITE_* las claves comunes del metadata del idioma.
load_site_vars() {
    local lang="$1" meta="${TEMPLATE_DIR}/metadata-${lang}.yaml"
    SITE_NAV_HOME=$(yaml_get "$meta" "nav-home")
    SITE_TITLE=$(yaml_get "$meta" "site-title")
    SITE_DESCRIPTION=$(yaml_get "$meta" "site-description")
    SITE_NAV_LABEL=$(yaml_get "$meta" "nav-label")
    SITE_SKIP_LINK=$(yaml_get "$meta" "skip-link")
    SITE_FOOTER=$(yaml_get "$meta" "footer")
    [ -n "$SITE_NAV_HOME" ] || SITE_NAV_HOME="Home"
    [ -n "$SITE_TITLE" ] || SITE_TITLE="microdancing"
    [ -n "$SITE_DESCRIPTION" ] || SITE_DESCRIPTION="microdancing"
    [ -n "$SITE_NAV_LABEL" ] || SITE_NAV_LABEL="Main"
    [ -n "$SITE_SKIP_LINK" ] || SITE_SKIP_LINK="Skip to main content"
}

# Tarjeta de post en formato índice (la imprime por stdout): sólo el título es
# enlace. $4 = título de serie para la etiqueta series-tag (sólo en el índice;
# la página de serie lista sus propias partes y no la necesita).
post_card_html() {
    local post="$1" slug="$2" href="$3" series_tag="${4:-}"
    local title date summary
    title=$(yaml_get "$post" "title")
    if [ -z "$title" ]; then
        title=$(grep -m1 '^# ' "$post" | sed 's/^# //' || true)
    fi
    [ -n "$title" ] || title="$slug"
    date=$(yaml_get "$post" "date")
    summary=$(post_summary "$post" 30 "$title")
    [ -n "$summary" ] || summary="$title"
    title=$(html_escape "$title")
    summary=$(html_escape "$summary")

    printf '<li class="post-card">'
    printf '<h2><a href="%s">%s</a></h2>' "$href" "$title"
    [ -n "$date" ] && printf '<p class="date"><time datetime="%s">%s</time></p>' "$date" "$date"
    if [ -n "$series_tag" ]; then
        printf '<p class="series-tag">%s</p>' "$(html_escape "$series_tag")"
    fi
    [ -n "$summary" ] && printf '<p class="summary">%s</p>' "$summary"
    printf '</li>\n'
}

# Agrupa y valida las series de un idioma, y deja listo el bloque "Parte N de M"
# de cada post: conteo, título y vecinos se calculan POR IDIOMA, así una parte
# publicada sólo en español no genera enlaces rotos ni "Parte 2 de 1" en inglés.
# Falla (return 1) con mensaje explícito si el frontmatter no respeta el contrato.
series_prepare() {
    local lang="$1"
    local content_lang_dir="${CONTENT_DIR}/${lang}"

    SERIES_N=() SERIES_M=() SERIES_TITLE=() SERIES_PREV=() SERIES_NEXT=()
    SERIES_SLUGS=() SERIES_IDS=()
    SERIES_LABEL=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "series-label")
    [ -n "$SERIES_LABEL" ] || SERIES_LABEL="Series"
    [ -d "$content_lang_dir" ] || return 0

    # Recolecta "id<TAB>order<TAB>date<TAB>slug<TAB>path" de los posts con serie.
    # La numeración visible es POSICIONAL (idx+1 sobre las partes presentes en
    # este idioma), no el series_order crudo: así una parte publicada sólo en un
    # idioma sale "Parte 1 de 1" y un hueco (1, 3) da "1 de 2" y "2 de 2",
    # nunca "Parte 3 de 2". series_order sólo define el ORDEN.
    local -a rows=() ids=()
    local -A seen=()
    local post base slug date series order row
    for post in "${content_lang_dir}"/*.md; do
        [ -f "$post" ] || continue
        series=$(yaml_get "$post" "series")
        if [ -z "$series" ]; then
            # Clave ausente = post sin serie (normal). Clave PRESENTE pero
            # vacía ('series:' o 'series: ""') = casi seguro un typo en el id:
            # fallar claro en vez de ignorar en silencio (ticket py7).
            # La búsqueda se acota al frontmatter: una línea 'series:' suelta
            # en el cuerpo (ejemplo YAML en un code fence) no es la clave.
            if sed -n '2,/^---/{/^---/d;p}' "$post" | grep -q '^series:'; then
                echo "Error: series vacía en ${post} (la clave series: existe sin valor)" >&2
                return 1
            fi
            continue
        fi
        if ! [[ "$series" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
            echo "Error: series inválida '${series}' en ${post} (se espera kebab-case: ^[a-z0-9]+(-[a-z0-9]+)*\$)" >&2
            return 1
        fi
        # 'series-label' es la clave reservada del aria-label del nav.
        if [ "$series" = "label" ]; then
            echo "Error: 'label' no puede ser id de serie (colisiona con la clave reservada series-label) en ${post}" >&2
            return 1
        fi
        order=$(yaml_get "$post" "series_order")
        # Recorta espacios finales: yaml_get no los quita y un `1 ` invisible
        # fallaba con un mensaje que mostraba un valor aparentemente válido.
        order=$(printf '%s' "$order" | sed 's/[[:space:]]*$//')
        if [ -n "$order" ]; then
            if ! [[ "$order" =~ ^[0-9]+$ ]] || [ "$((10#$order))" -lt 1 ]; then
                echo "Error: series_order inválido '${order}' en ${post} (se espera un entero >= 1)" >&2
                return 1
            fi
            # Normaliza antes de usar: '010' es 10, no octal (printf %d y -lt
            # interpretan el cero inicial como base octal).
            order=$((10#$order))
        fi
        base=$(basename "$post" .md)
        slug="${base#[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-}"
        date=$(yaml_get "$post" "date")
        # El registro usa tabs como separador: un campo vacío desplazaría los
        # siguientes (el tab es whitespace de IFS), así que se validan acá.
        if [ -z "$date" ]; then
            echo "Error: post sin fecha: ${post}" >&2
            return 1
        fi
        rows+=("${series}"$'\t'"${order:-0}"$'\t'"${date}"$'\t'"${slug}"$'\t'"${post}")
        if [ -z "${seen[$series]:-}" ]; then
            seen[$series]=1
            ids+=("$series")
        fi
    done

    local id count idx
    local -a members=() missing=() sorted=() slugs=()
    local -A order_files=()
    for id in ${ids[@]+"${ids[@]}"}; do
        members=()
        for row in ${rows[@]+"${rows[@]}"}; do
            [ "${row%%$'\t'*}" = "$id" ] || continue
            members+=("${row#*$'\t'}")
        done
        count=${#members[@]}

        # series_order es obligatorio en cuanto la serie tiene 2+ partes.
        if [ "$count" -ge 2 ]; then
            missing=()
            for row in "${members[@]}"; do
                IFS=$'\t' read -r order date slug post <<< "$row"
                [ "$order" != "0" ] || missing+=("$post")
            done
            if [ "${#missing[@]}" -gt 0 ]; then
                echo "Error: la serie '${id}' tiene ${count} partes y falta series_order en: ${missing[*]}" >&2
                return 1
            fi
        fi

        # series_order duplicado: nombra los dos archivos.
        order_files=()
        for row in "${members[@]}"; do
            IFS=$'\t' read -r order date slug post <<< "$row"
            if [ -n "${order_files[$order]:-}" ]; then
                echo "Error: series_order ${order} duplicado en la serie '${id}': ${order_files[$order]} y ${post}" >&2
                return 1
            fi
            order_files[$order]="$post"
        done

        # (order, date, slug). Una serie de una sola parte se numera 1 de 1.
        # Con series_order único el desempate por date/slug no se ejerce, pero
        # queda como está en el contrato.
        sorted=()
        if [ "$count" -eq 1 ]; then
            IFS=$'\t' read -r order date slug post <<< "${members[0]}"
            sorted+=(1$'\t'"${date}"$'\t'"${slug}"$'\t'"${post}")
        else
            for row in "${members[@]}"; do
                IFS=$'\t' read -r order date slug post <<< "$row"
                sorted+=("$(printf '%06d\t%s\t%s\t%s' "$order" "$date" "$slug" "$post")")
            done
            mapfile -t sorted < <(printf '%s\n' "${sorted[@]}" | sort -t$'\t' -k1,1n -k2,2 -k3,3)
        fi

        # La numeración visible es posicional: un hueco (1, 3) no produce
        # "Parte 3 de 2", sólo dos partes numeradas 1 y 2.
        idx=0
        slugs=()
        for row in "${sorted[@]}"; do
            IFS=$'\t' read -r order date slug post <<< "$row"
            slugs+=("$slug")
            idx=$((idx + 1))
        done

        local title
        title=$(series_title "$lang" "$id")
        SERIES_SLUGS["${lang}|${id}"]="${slugs[*]}"
        local n
        idx=0
        for row in "${sorted[@]}"; do
            IFS=$'\t' read -r order date slug post <<< "$row"
            n=$((idx + 1))
            SERIES_N["${lang}|${slug}"]="$n"
            SERIES_M["${lang}|${slug}"]="$count"
            SERIES_TITLE["${lang}|${slug}"]="$title"
            if [ "$idx" -gt 0 ]; then
                SERIES_PREV["${lang}|${slug}"]="${slugs[$((idx - 1))]}"
            fi
            if [ "$idx" -lt "$((count - 1))" ]; then
                SERIES_NEXT["${lang}|${slug}"]="${slugs[$((idx + 1))]}"
            fi
            idx=$((idx + 1))
        done
    done
    # Ids de las series de este idioma, para el generador de páginas de serie.
    SERIES_IDS["${lang}"]="${ids[*]:-}"
}

build_post() {
    local input_file="$1"
    local lang="$2"
    local filename
    filename=$(basename "$input_file" .md)
    filename="${filename#[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-}"
    local output_file="${OUTPUT_DIR}/${lang}/posts/${filename}.html"

    mkdir -p "${OUTPUT_DIR}/${lang}/posts"

    local title summary
    title=$(yaml_get "$input_file" "title")
    [ -n "$title" ] || title=$(grep -m1 '^# ' "$input_file" | sed 's/^# //' || true)
    summary=$(post_summary "$input_file" 40 "$title")
    [ -n "$summary" ] || summary="$title"

    local cur_es="" cur_en=""
    [ "$lang" = "es" ] && cur_es=' aria-current="page"'
    [ "$lang" = "en" ] && cur_en=' aria-current="page"'

    # El bloque de serie se arma sólo si el post pertenece a una serie: así los
    # posts sin serie generan exactamente el mismo HTML que antes (pass-to-pass:
    # un $if()$ en la plantilla dejaría espacios en blanco de más).
    local -a series_vars=()
    local skey="${lang}|${filename}"
    if [ -n "${SERIES_TITLE[$skey]:-}" ]; then
        local n="${SERIES_N[$skey]}" m="${SERIES_M[$skey]}" links=""
        if [ -n "${SERIES_PREV[$skey]:-}" ]; then
            links+=$'\n                        '"$(series_link_html "$lang" "${SERIES_PREV[$skey]}" "$((n - 1))" prev)"
        fi
        if [ -n "${SERIES_NEXT[$skey]:-}" ]; then
            links+=$'\n                        '"$(series_link_html "$lang" "${SERIES_NEXT[$skey]}" "$((n + 1))" next)"
        fi
        local nav_html
        nav_html=$(render_template "${TEMPLATE_DIR}/series-nav.html" \
            "series-label=$(html_attr_escape "$SERIES_LABEL")" \
            "series-title=$(html_escape "${SERIES_TITLE[$skey]}")" \
            "series-part=$(html_escape "$(series_part_label "$lang" "$n" "$m")")" \
            "series-links=${links}")
        # El salto de línea inicial deja el bloque en su propia línea sin que
        # `$if()` deje espacios cuando el post no tiene serie.
        series_vars+=(-V "series-nav=$(printf '\n%s' "$nav_html")")
    fi

    pandoc "$input_file" \
        --standalone \
        --template="${TEMPLATE_DIR}/post.html" \
        --metadata-file="${TEMPLATE_DIR}/metadata-${lang}.yaml" \
        -V base-path="$BASE_PATH" \
        -V "page-description=$(html_attr_escape "$summary")" \
        -V "cur-es=${cur_es}" \
        -V "cur-en=${cur_en}" \
        ${series_vars[@]+"${series_vars[@]}"} \
        -o "$output_file"

    echo "Built: $output_file"
}

build_index() {
    local lang="$1"
    local posts_html=""
    local content_lang_dir="${CONTENT_DIR}/${lang}"

    local -a all_posts=("${content_lang_dir}"/*.md)
    local idx
    for ((idx=${#all_posts[@]}-1; idx>=0; idx--)); do
        local post="${all_posts[$idx]}"
        [ -f "$post" ] || continue
        local filename
        filename="$(basename "$post" .md)"
        filename="${filename#[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-}"

        # Etiqueta de serie en texto plano (sin enlace): el título visible sale
        # de series_prepare, igual que el nav del post, para que no diverjan.
        local skey="${lang}|${filename}"
        posts_html+="$(post_card_html "$post" "$filename" "posts/${filename}.html" "${SERIES_TITLE[$skey]:-}")"$'\n'
    done

    load_site_vars "$lang"
    local nav_home="${SITE_NAV_HOME}" site_title="${SITE_TITLE}" site_description="${SITE_DESCRIPTION}"
    local nav_label="${SITE_NAV_LABEL}" skip_link="${SITE_SKIP_LINK}" footer="${SITE_FOOTER}"

    local cur_es="" cur_en=""
    [ "$lang" = "es" ] && cur_es=' aria-current="page"'
    [ "$lang" = "en" ] && cur_en=' aria-current="page"'

    mkdir -p "${OUTPUT_DIR}/${lang}"
    render_template "${TEMPLATE_DIR}/index.html" \
        "posts=${posts_html}" \
        "lang=${lang}" \
        "nav-home=${nav_home}" \
        "site-title=${site_title}" \
        "page-title=${site_title}" \
        "page-description=$(html_attr_escape "$site_description")" \
        "page-h1=${site_title}" \
        "page-h1-class= class=\"visually-hidden\"" \
        "asset-prefix=../" \
        "nav-label=$(html_attr_escape "$nav_label")" \
        "skip-link=$(html_attr_escape "$skip_link")" \
        "footer=$(html_attr_escape "$footer")" \
        "cur-es=${cur_es}" \
        "cur-en=${cur_en}" \
        "base-path=${BASE_PATH}" \
        > "${OUTPUT_DIR}/${lang}/index.html"

    echo "Built: ${OUTPUT_DIR}/${lang}/index.html"
}

# Genera public/<lang>/series/<id>.html: la lista de partes de una serie en
# un idioma, con el formato de tarjeta del índice. Reutiliza index.html con
# page-h1 visible (el nombre de la serie) y rutas para su profundidad.
build_series_page() {
    local lang="$1" id="$2"
    local skey="${lang}|${id}"
    local stitle
    stitle=$(series_title "$lang" "$id")

    local -a slugs
    read -r -a slugs <<< "${SERIES_SLUGS[$skey]:-}"
    [ "${#slugs[@]}" -gt 0 ] || return 0

    local content_lang_dir="${CONTENT_DIR}/${lang}"
    local posts_html=""
    local parts_desc=""
    local idx
    for ((idx=0; idx<${#slugs[@]}; idx++)); do
        local slug="${slugs[$idx]}"
        local -a matches
        matches=("${content_lang_dir}/"[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-"${slug}".md)
        local post="${matches[0]}"
        [ -f "$post" ] || continue

        # Mismo formato de tarjeta que el índice (sin etiqueta de serie: acá
        # se lista la propia serie). $() recorta el newline final: se agrega.
        posts_html+="$(post_card_html "$post" "$slug" "../posts/${slug}.html")"$'\n'

        # Descripción: "<serie> — Parte 1 de 2, Parte 2 de 2" (labels i18n).
        parts_desc+="${parts_desc:+, }$(series_part_label "$lang" "$((idx + 1))" "${#slugs[@]}")"
    done

    load_site_vars "$lang"
    local nav_home="${SITE_NAV_HOME}" site_title="${SITE_TITLE}"
    local nav_label="${SITE_NAV_LABEL}" skip_link="${SITE_SKIP_LINK}" footer="${SITE_FOOTER}"
    local cur_es="" cur_en=""
    [ "$lang" = "es" ] && cur_es=' aria-current="page"'
    [ "$lang" = "en" ] && cur_en=' aria-current="page"'

    mkdir -p "${OUTPUT_DIR}/${lang}/series"
    render_template "${TEMPLATE_DIR}/index.html" \
        "posts=${posts_html}" \
        "lang=${lang}" \
        "nav-home=${nav_home}" \
        "site-title=${site_title}" \
        "page-title=${stitle} — ${site_title}" \
        "page-description=$(html_attr_escape "${stitle} — ${parts_desc}")" \
        "page-h1=$(html_escape "$stitle")" \
        "page-h1-class=" \
        "asset-prefix=../../" \
        "nav-label=$(html_attr_escape "$nav_label")" \
        "skip-link=$(html_attr_escape "$skip_link")" \
        "footer=$(html_attr_escape "$footer")" \
        "cur-es=${cur_es}" \
        "cur-en=${cur_en}" \
        "base-path=${BASE_PATH}" \
        > "${OUTPUT_DIR}/${lang}/series/${id}.html"

    echo "Built: ${OUTPUT_DIR}/${lang}/series/${id}.html"
}

# Página de serie para cada serie con posts en el idioma.
build_series_pages() {
    local lang="$1"
    local id
    for id in ${SERIES_IDS["${lang}"]:-}; do
        build_series_page "$lang" "$id"
    done
}

# Genera el feed RSS de un idioma.
# $1 = idioma, $2 = path del feed relativo a OUTPUT_DIR (por defecto /<lang>/rss.xml)
build_feed() {
    local lang="$1"
    local self_path="${2:-/${lang}/rss.xml}"
    local content_lang_dir="${CONTENT_DIR}/${lang}"
    [ -d "$content_lang_dir" ] || return 0

    local meta="${TEMPLATE_DIR}/metadata-${lang}.yaml"
    local site_title site_description site_url
    site_title=$(yaml_get "$meta" "site-title")
    site_description=$(yaml_get "$meta" "site-description")
    site_url=$(yaml_get "$meta" "site-url")
    site_url="${SITE_URL:-${site_url}}"
    site_url="${site_url%/}"

    if [ -z "$site_title" ] || [ -z "$site_description" ] || [ -z "$site_url" ]; then
        echo "Error: metadata-${lang}.yaml necesita site-title, site-description y site-url" >&2
        return 1
    fi

    local -a rows=()
    local post
    for post in "${content_lang_dir}"/*.md; do
        [ -f "$post" ] || continue
        local base filename date title summary pubdate
        base=$(basename "$post" .md)
        filename="${base#[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]-}"
        date=$(yaml_get "$post" "date")
        title=$(yaml_get "$post" "title")
        [ -n "$title" ] || title=$(grep -m1 '^# ' "$post" | sed 's/^# *//' || true)
        [ -n "$title" ] || title="$filename"

        if [ -z "$date" ]; then
            echo "Error: post sin fecha: ${post}" >&2
            return 1
        fi
        if ! pubdate=$(rfc822_date "$date"); then
            echo "Error: fecha inválida '${date}' en ${post} (se espera YYYY-MM-DD)" >&2
            return 1
        fi

        summary=$(post_summary "$post" 40 "$title")
        [ -n "$summary" ] || summary="$title"

        # Categoría de serie para el feed: nombre visible de la serie del post
        # (series_title no depende de los arrays SERIES_*: build_feed corre
        # fuera del loop de idiomas y éstos se resetean en cada series_prepare).
        local cat_name=""
        local sid
        sid=$(yaml_get "$post" "series")
        if [ -n "$sid" ]; then
            cat_name=$(series_title "$lang" "$sid")
            cat_name="${cat_name//$'\t'/ }"
        fi

        # Los campos del registro se separan por tabuladores: no pueden contener tabs.
        title="${title//$'\t'/ }"
        summary="${summary//$'\t'/ }"

        rows+=("${date}"$'\t'"${filename}"$'\t'"${title}"$'\t'"${summary}"$'\t'"${pubdate}"$'\t'"${cat_name}")
    done

    local items=""
    local date filename title summary pubdate link cat_name
    # Host de site-url para el domain de <category> (sin scheme ni path).
    local cat_host
    cat_host=$(printf '%s' "$site_url" | sed -E 's#^[A-Za-z][A-Za-z0-9+.-]*://##; s#/.*$##')
    while IFS=$'\t' read -r date filename title summary pubdate cat_name; do
        [ -n "$filename" ] || continue
        link="${site_url}${BASE_PATH}/${lang}/posts/${filename}.html"
        local category=""
        if [ -n "$cat_name" ]; then
            category=$'\n      <category domain="'"${cat_host}"'">'"$(xml_escape "$cat_name")"'</category>'
        fi
        items+="$(render_template "${TEMPLATE_DIR}/rss-item.xml" \
            "title=$(xml_escape "$title")" \
            "link=$(xml_escape "$link")" \
            "pubdate=$(xml_escape "$pubdate")" \
            "description=$(xml_escape "$summary")" \
            "category=${category}")
"
    done < <(printf '%s\n' ${rows[@]+"${rows[@]}"} | sort -t$'\t' -k1,1r)

    local feed_path="${OUTPUT_DIR}${self_path}"
    mkdir -p "$(dirname "$feed_path")"

    render_template "${TEMPLATE_DIR}/rss.xml" \
        "title=$(xml_escape "$site_title")" \
        "link=$(xml_escape "${site_url}${BASE_PATH}/${lang}/")" \
        "description=$(xml_escape "$site_description")" \
        "language=${lang}" \
        "last-build=$(build_timestamp)" \
        "self-link=$(xml_escape "${site_url}${BASE_PATH}${self_path}")" \
        "items=${items}" \
        > "$feed_path"

    echo "Built: ${feed_path}"
}

build_redirect() {
    render_template "${TEMPLATE_DIR}/redirect.html" "base-path=${BASE_PATH}" > "${OUTPUT_DIR}/index.html"
    echo "Built: ${OUTPUT_DIR}/index.html (redirect)"
}

copy_assets() {
    if [ -d "${TEMPLATE_DIR}/assets" ]; then
        cp -r "${TEMPLATE_DIR}/assets" "${OUTPUT_DIR}/"
        echo "Copied assets"
    fi
}

clean() {
    rm -rf "${OUTPUT_DIR}"
    echo "Cleaned ${OUTPUT_DIR}"
}

build_cleanup() {
    # Si el build no llegó al swap, el directorio temporal se borra.
    if [ -n "${BUILD_TMP_DIR:-}" ] && [ -d "${BUILD_TMP_DIR}" ]; then
        rm -rf "${BUILD_TMP_DIR}"
    fi
}

build_all() {
    # Build atómico: se construye en un directorio temporal y se cambia por el
    # final solo si todo salió bien. Así un build fallido no deja el sitio a
    # medias ni conserva HTML de posts que ya no existen.
    local final_dir="${OUTPUT_DIR}"
    local tmp_dir="${OUTPUT_DIR}.tmp"
    rm -rf "$tmp_dir"
    BUILD_TMP_DIR="${tmp_dir}"
    trap build_cleanup EXIT
    OUTPUT_DIR="${tmp_dir}"
    mkdir -p "${OUTPUT_DIR}"

    for lang in "${LANGUAGES[@]}"; do
        local content_lang_dir="${CONTENT_DIR}/${lang}"
        [ -d "$content_lang_dir" ] || continue

        series_prepare "$lang" || return 1

        for post in "${content_lang_dir}"/*.md; do
            [ -f "$post" ] || continue
            build_post "$post" "$lang"
        done

        build_index "$lang"
        build_series_pages "$lang"
    done

    for lang in "${LANGUAGES[@]}"; do
        build_feed "$lang"
    done

    # Feed por defecto en la raíz del sitio (mismo contenido que el español).
    if [ -d "${CONTENT_DIR}/es" ]; then
        build_feed "es" "/feed.xml"
    fi

    copy_assets
    build_redirect
    echo "Build complete!"

    # Swap atómico: el directorio final pasa a ser el que acabamos de construir.
    OUTPUT_DIR="${final_dir}"
    rm -rf "${final_dir}"
    mv "${tmp_dir}" "${final_dir}"
    BUILD_TMP_DIR=""
    trap - EXIT
}

case "${1:-build}" in
    build)
        build_all
        ;;
    clean)
        clean
        ;;
    post)
        # `just build-post <file>` pasa sólo el archivo: el idioma sale del path
        # (content/posts/<lang>/<archivo>.md).
        post_file="${2:-}"
        post_lang="${3:-}"
        if [ -z "$post_lang" ]; then
            if [ -z "$post_file" ]; then
                echo "Usage: $0 post <file> [lang]" >&2
                exit 1
            fi
            post_lang=$(basename "$(dirname "$post_file")")
        fi
        case " ${LANGUAGES[*]} " in
            *" ${post_lang} "*) ;;
            *) echo "Error: no se pudo determinar el idioma de '${post_file}' (se espera content/posts/<lang>/<archivo>.md)" >&2
               exit 1 ;;
        esac
        # Un idioma explícito que contradice el directorio del archivo dejaría el
        # post fuera de su serie y con el chrome del otro idioma.
        if [ "$(basename "$(dirname "$post_file")")" != "$post_lang" ]; then
            echo "Error: '${post_file}' no está en ${CONTENT_DIR}/${post_lang}/" >&2
            exit 1
        fi
        series_prepare "$post_lang"
        build_post "$post_file" "$post_lang"
        ;;
    index)
        build_index "$2"
        ;;
    feed)
        build_feed "$2"
        ;;
    *)
        echo "Usage: $0 {build|clean|post <file> <lang>|index <lang>|feed <lang>}"
        exit 1
        ;;
esac
