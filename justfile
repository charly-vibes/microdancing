# Blog justfile - comandos iguales para CI y local

set shell := ["bash", "-euo", "pipefail", "-c"]

# Directorios
content_dir := "content/posts"
output_dir := "public"
template_dir := "templates"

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

# Build + validación
ci: check-deps test test-a11y test-newsletter build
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

# Crear un nuevo post
new slug:
    #!/usr/bin/env bash
    set -euo pipefail
    post_date=$(date +%Y-%m-%d)
    file="{{ content_dir }}/{{ slug }}.md"
    if [ -f "$file" ]; then
        echo "Error: $file ya existe"
        exit 1
    fi
    printf '%s\n' "---" "title: \"{{ slug }}\"" "date: $post_date" "---" "" "# {{ slug }}" "" > "$file"
    echo "Creado: $file"

# Listar todos los posts
list:
    @ls -1 {{ content_dir }}/*.md 2>/dev/null || echo "No hay posts"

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
