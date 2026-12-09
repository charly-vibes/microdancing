# Blog justfile - comandos iguales para CI y local

set shell := ["bash", "-euo", "pipefail", "-c"]
# Los argumentos de las recetas llegan como "$1".., no interpolados en el script:
# `{{ slug }}` dentro de comillas ejecuta la sustitución que traiga el slug.
set positional-arguments

# Directorios (mismo contrato que scripts/build.sh: override por entorno)
content_dir := env_var_or_default("CONTENT_DIR", "content/posts")
output_dir := env_var_or_default("OUTPUT_DIR", "public")
template_dir := "templates"

# Idiomas del sitio. Espeja LANGUAGES=("es" "en") de scripts/build.sh: si
# agregás un idioma, cambialo en los dos lugares.
langs := "es en"

# Comando por defecto
default: build

# Construir el sitio completo
build:
    ./scripts/build.sh build

# Construir solo el feed RSS de una idioma
build-feed lang:
    ./scripts/build.sh feed {{ lang }}

# Validar los feeds RSS generados
test:
    ./scripts/test_feed.sh

# Validar la accesibilidad estática del sitio generado
test-a11y:
    ./scripts/test_a11y.sh

# Validar el pipeline del newsletter (edición, simulación, ledger)
test-newsletter:
    ./scripts/test_newsletter.sh

# Validar el scaffold de posts (just new / just list)
test-scaffold:
    ./scripts/test_scaffold.sh

# Validar el soporte de series en la página del post
test-series:
    ./scripts/test_series.sh

# Build + validación (el build real corre antes que los tests que también
# construyen: así el diagnóstico del build no queda tapado por ellos)
ci: check-deps test test-a11y test-newsletter build test-scaffold test-series
    @echo "Build CI completado"

# Limpiar archivos generados
clean:
    ./scripts/build.sh clean

# Construir un post específico
build-post file:
    ./scripts/build.sh post {{ file }}

# Regenerar solo el índice
build-index:
    ./scripts/build.sh index

# Servidor local de desarrollo (requiere python)
serve:
    BASE_PATH="" ./scripts/build.sh build
    @echo "Sirviendo en http://localhost:8000"
    python3 -m http.server 8000 --directory {{ output_dir }}

# Crear un nuevo post: just new <lang> <slug> [series] [order]
new lang slug series="" order="":
    #!/usr/bin/env bash
    set -euo pipefail
    lang="$1"
    slug="$2"
    series="${3-}"
    order="${4-}"
    case " {{ langs }} " in
        *" ${lang} "*) ;;
        *) echo "Error: idioma inválido '${lang}' (usar: {{ langs }})" >&2; exit 1 ;;
    esac
    if ! [[ "$slug" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
        echo "Error: slug inválido '${slug}' (kebab-case: minúsculas, dígitos y guiones)" >&2
        exit 1
    fi
    if [ -n "$series" ] || [ -n "$order" ]; then
        if [ -z "$series" ] || [ -z "$order" ]; then
            echo "Error: series y order van juntos (just new <lang> <slug> <series> <order>)" >&2
            exit 1
        fi
        if ! [[ "$order" =~ ^[1-9][0-9]*$ ]]; then
            echo "Error: order debe ser un entero >= 1 (recibido: '${order}')" >&2
            exit 1
        fi
        if ! [[ "$series" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]]; then
            echo "Error: series inválida '${series}' (mismo formato que el slug)" >&2
            exit 1
        fi
    fi
    post_date=$(date +%Y-%m-%d)
    lang_dir="{{ content_dir }}/${lang}"
    file="${lang_dir}/${post_date}-${slug}.md"
    mkdir -p "$lang_dir"
    shopt -s nullglob
    hits=("${lang_dir}"/????-??-??-"${slug}".md)
    shopt -u nullglob
    if [ "${#hits[@]}" -gt 0 ] || [ -e "${lang_dir}/${slug}.md" ]; then
        echo "Error: ya existe un post para el slug '${slug}' en ${lang}: ${hits[*]:-${lang_dir}/${slug}.md}" >&2
        exit 1
    fi
    title=$(printf '%s\n' "$slug" | tr '-' ' ' \
        | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) substr($i,2); print}')
    {
        # lang y series son forward-compat: el nav "Parte N de M" los consume en x6n.2.
        printf '%s\n' "---" "title: \"${title}\"" "date: $post_date" "lang: ${lang}"
        if [ -n "$series" ]; then
            printf '%s\n' "series: ${series}" "series_order: ${order}"
        fi
        printf '%s\n' "---" "" "# ${title}" ""
    } > "$file"
    echo "Creado: $file"

# Listar posts: just list [lang]
list lang="":
    #!/usr/bin/env bash
    set -euo pipefail
    lang="${1-}"
    langs=({{ langs }})
    if [ -n "$lang" ]; then
        case " {{ langs }} " in
            *" ${lang} "*) langs=("$lang") ;;
            *) echo "Error: idioma inválido '${lang}' (usar: {{ langs }})" >&2; exit 1 ;;
        esac
    fi
    found=0
    for lang in "${langs[@]}"; do
        dir="{{ content_dir }}/${lang}"
        shopt -s nullglob
        files=("$dir"/*.md)
        shopt -u nullglob
        for file in "${files[@]}"; do
            echo "${lang}/$(basename "$file")"
            found=1
        done
    done
    [ "$found" = "1" ] || echo "No hay posts"

# Watch y rebuild (requiere entr)
watch:
    @echo "Observando cambios en {{ content_dir }}..."
    find {{ content_dir }} {{ template_dir }} -type f | entr -c just build

# Verificar que pandoc está instalado
check-deps:
    @command -v pandoc >/dev/null 2>&1 || { echo "Error: pandoc no instalado"; exit 1; }
    @command -v python3 >/dev/null 2>&1 || { echo "Error: python3 no instalado (lo necesitan el build y los tests)"; exit 1; }
    @echo "Dependencias OK"

# Previsualizar un post específico en el navegador
preview file: build
    @xdg-open {{ output_dir }}/posts/$(basename {{ file }} .md).html 2>/dev/null || \
     open {{ output_dir }}/posts/$(basename {{ file }} .md).html 2>/dev/null || \
     echo "Abre manualmente: {{ output_dir }}/posts/$(basename {{ file }} .md).html"

# Publicar un borrador (mover de drafts/ a content/posts/{lang}/)
publish file lang="es":
    #!/usr/bin/env bash
    set -euo pipefail
    src="drafts/{{ file }}"
    dest="{{ content_dir }}/{{ lang }}/$(basename {{ file }})"
    if [ ! -f "$src" ]; then
        echo "Error: $src no existe"
        exit 1
    fi
    if [ -f "$dest" ]; then
        echo "Error: $dest ya existe"
        exit 1
    fi
    mv "$src" "$dest"
    echo "Publicado: $src → $dest"

# Listar borradores
drafts:
    @ls -1 drafts/*.md 2>/dev/null || echo "No hay borradores"
