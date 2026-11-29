#!/usr/bin/env bash
set -euo pipefail

CONTENT_DIR="${CONTENT_DIR:-content/posts}"
OUTPUT_DIR="${OUTPUT_DIR:-public}"
TEMPLATE_DIR="${TEMPLATE_DIR:-templates}"
BASE_PATH="${BASE_PATH-/microdancing}"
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

# Escapa texto para contenido XML.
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
# y un valor multilínea rompe el comando de sed.
render_template() {
    local file="$1"
    shift
    local out
    out=$(cat "$file")
    local pair key value
    for pair in "$@"; do
        key="${pair%%=*}"
        value="${pair#*=}"
        out=$(KEY="$key" VALUE="$value" awk '{
            k = ENVIRON["KEY"]; v = ENVIRON["VALUE"];
            line = $0
            while ((i = index(line, "{{" k "}}")) > 0)
                line = substr(line, 1, i - 1) v substr(line, i + length(k) + 4)
            print line
        }' <<< "$out")
    done
    printf '%s' "$out"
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
# Descarta el front matter, la navegación de secciones y los marcadores de
# progreso (no son prosa), el H1 que repite el título, y limpia los artefactos
# de Markdown (enlaces, notas al pie, énfasis). Añade "…" solo si trunca.
post_summary() {
    local post="$1" words="${2:-40}" title="${3-}"
    local body
    body=$(awk '
        NR == 1 && $0 ~ /^---[[:space:]]*$/ { fm = 1; next }
        fm == 1 { if ($0 ~ /^---[[:space:]]*$/) fm = 2; next }
        fm == 2 && $0 ~ /^[[:space:]]*$/ { next }
        # La navegación de secciones y los marcadores de progreso no son prosa.
        /<nav[^>]*progress-nav/ { next }
        /<span[^>]*progress-marker/ { next }
        { print }
    ' "$post" | awk -v title="$title" '
        BEGIN { done = 0 }
        !done && /^#[[:space:]]/ {
            done = 1
            h = $0
            sub(/^#[[:space:]]+/, "", h)
            if (title == "" || h == title) next
        }
        { print }
    ')

    printf '%s\n' "$body" \
        | pandoc -f markdown -t plain --wrap=none 2>/dev/null \
        | tr '\n\t' '  ' \
        | tr -s ' ' \
        | sed -e 's/\[\^[^]]*\]//g' -e 's/\[[0-9]\{1,\}\]//g' \
        | awk -v max="$words" '{
            n = split($0, w, " ")
            total = 0
            for (i = 1; i <= n; i++) if (w[i] != "") total++
            out = ""; c = 0
            for (i = 1; i <= n && c < max; i++) {
                if (w[i] == "") continue
                out = out (c ? " " : "") w[i]
                c++
            }
            if (total > max) out = out "…"
            print out
        }'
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

    pandoc "$input_file" \
        --standalone \
        --template="${TEMPLATE_DIR}/post.html" \
        --metadata-file="${TEMPLATE_DIR}/metadata-${lang}.yaml" \
        -V base-path="$BASE_PATH" \
        -V "page-description=$(html_attr_escape "$summary")" \
        -V "cur-es=${cur_es}" \
        -V "cur-en=${cur_en}" \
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

        local title
        title=$(yaml_get "$post" "title")
        if [ -z "$title" ]; then
            title=$(grep -m1 '^# ' "$post" | sed 's/^# //' || true)
        fi
        if [ -z "$title" ]; then
            title="$filename"
        fi

        local date
        date=$(yaml_get "$post" "date")

        local summary
        summary=$(post_summary "$post" 30 "$title")
        [ -n "$summary" ] || summary="$title"

        title="${title//&/\&amp;}"
        title="${title//</\&lt;}"
        title="${title//>/\&gt;}"
        summary="${summary//&/\&amp;}"
        summary="${summary//</\&lt;}"
        summary="${summary//>/\&gt;}"

        # Solo el título es el enlace: el resto de la tarjeta es contexto.
        posts_html+="<li class=\"post-card\">"
        posts_html+="<h2><a href=\"posts/${filename}.html\">${title}</a></h2>"
        [ -n "$date" ] && posts_html+="<p class=\"date\"><time datetime=\"${date}\">${date}</time></p>"
        [ -n "$summary" ] && posts_html+="<p class=\"summary\">${summary}</p>"
        posts_html+="</li>
"
    done

    # Load nav labels from metadata
    local nav_home site_title site_description nav_label skip_link footer
    nav_home=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "nav-home")
    site_title=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "site-title")
    site_description=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "site-description")
    nav_label=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "nav-label")
    skip_link=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "skip-link")
    footer=$(yaml_get "${TEMPLATE_DIR}/metadata-${lang}.yaml" "footer")
    [ -n "$nav_home" ] || nav_home="Home"
    [ -n "$site_title" ] || site_title="microdancing"
    [ -n "$site_description" ] || site_description="microdancing"
    [ -n "$nav_label" ] || nav_label="Main"
    [ -n "$skip_link" ] || skip_link="Skip to main content"

    local cur_es="" cur_en=""
    [ "$lang" = "es" ] && cur_es=' aria-current="page"'
    [ "$lang" = "en" ] && cur_en=' aria-current="page"'

    mkdir -p "${OUTPUT_DIR}/${lang}"
    render_template "${TEMPLATE_DIR}/index.html" \
        "posts=${posts_html}" \
        "lang=${lang}" \
        "nav-home=${nav_home}" \
        "site-title=${site_title}" \
        "site-description=$(html_attr_escape "$site_description")" \
        "nav-label=$(html_attr_escape "$nav_label")" \
        "skip-link=$(html_attr_escape "$skip_link")" \
        "footer=$(html_attr_escape "$footer")" \
        "cur-es=${cur_es}" \
        "cur-en=${cur_en}" \
        "base-path=${BASE_PATH}" \
        > "${OUTPUT_DIR}/${lang}/index.html"

    echo "Built: ${OUTPUT_DIR}/${lang}/index.html"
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

        # Los campos del registro se separan por tabuladores: no pueden contener tabs.
        title="${title//$'\t'/ }"
        summary="${summary//$'\t'/ }"

        rows+=("${date}"$'\t'"${filename}"$'\t'"${title}"$'\t'"${summary}"$'\t'"${pubdate}")
    done

    local items=""
    local date filename title summary pubdate link
    while IFS=$'\t' read -r date filename title summary pubdate; do
        [ -n "$filename" ] || continue
        link="${site_url}${BASE_PATH}/${lang}/posts/${filename}.html"
        items+="$(render_template "${TEMPLATE_DIR}/rss-item.xml" \
            "title=$(xml_escape "$title")" \
            "link=$(xml_escape "$link")" \
            "pubdate=$(xml_escape "$pubdate")" \
            "description=$(xml_escape "$summary")")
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

build_all() {
    # Empieza de cero: si no, la salida arrastra posts borrados o renombrados.
    clean
    mkdir -p "${OUTPUT_DIR}"

    for lang in "${LANGUAGES[@]}"; do
        local content_lang_dir="${CONTENT_DIR}/${lang}"
        [ -d "$content_lang_dir" ] || continue

        for post in "${content_lang_dir}"/*.md; do
            [ -f "$post" ] || continue
            build_post "$post" "$lang"
        done

        build_index "$lang"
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
}

case "${1:-build}" in
    build)
        build_all
        ;;
    clean)
        clean
        ;;
    post)
        build_post "$2" "$3"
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
