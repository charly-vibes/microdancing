#!/usr/bin/env bash
# Valida la accesibilidad estática del sitio generado (WCAG 2.2 AA, nivel A/AA):
# estructura de encabezados, skip link, foco visible, landmarks, nombre accesible
# de los enlaces, metadescripción, contraste y limpieza de la salida.
#
# No sustituye la prueba manual con lector de pantalla (NVDA/VoiceOver) ni
# Lighthouse/axe en navegador real: eso queda como paso manual documentado.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

BASE="${BASE:-/microdancing}"
OUTPUT_DIR="${OUT}/public" BASE_PATH="$BASE" ./scripts/build.sh build > "${OUT}/build.log"

python3 - "${OUT}/public" "${BASE}" <<'PY'
import os
import re
import sys

public, base = sys.argv[1], sys.argv[2]
errors = []


def check(cond, msg):
    if not cond:
        errors.append(msg)


def read(path):
    with open(path, encoding="utf-8") as fh:
        return fh.read()


def html_pages():
    for root, _dirs, files in os.walk(public):
        for name in files:
            if name.endswith(".html"):
                yield os.path.join(root, name)


def slug_posts(content_dir):
    if not os.path.isdir(content_dir):
        return set()
    out = set()
    for name in os.listdir(content_dir):
        if name.endswith(".md"):
            out.add(re.sub(r"^\d{4}-\d{2}-\d{2}-", "", name[:-3]) + ".html")
    return out


# --- 1. Estructura: un solo <h1> por página ---------------------------------
for page in html_pages():
    html = read(page)
    rel = os.path.relpath(page, public)
    h1s = re.findall(r"<h1\b", html)
    check(len(h1s) == 1, f"{rel}: se esperaba 1 <h1> y hay {len(h1s)}")

# --- 2. Skip link y objetivo <main id="main"> --------------------------------
for lang in ("es", "en"):
    index = os.path.join(public, lang, "index.html")
    if not os.path.isfile(index):
        continue
    html = read(index)
    check('class="skip-link"' in html and 'href="#main"' in html,
          f"{lang}/index.html: falta el skip link (#main)")
    check('<main id="main"' in html,
          f"{lang}/index.html: falta <main id=\"main\">")

# --- 3. Foco visible ---------------------------------------------------------
css_path = os.path.join(public, "assets", "style.css")
check(os.path.isfile(css_path), "assets/style.css: no se copió al output")
css = read(css_path) if os.path.isfile(css_path) else ""
focus_rules = re.findall(r"([^{}]*:focus-visible[^{}]*)\{([^}]*)\}", css)
check(any("outline" in body for _sel, body in focus_rules),
      "style.css: no hay regla :focus-visible con outline")
check("prefers-reduced-motion" in css,
      "style.css: falta el bloque prefers-reduced-motion")

# --- 4. Landmarks, aria-current y metadescripción ---------------------------
for page in html_pages():
    html = read(page)
    rel = os.path.relpath(page, public)
    check(re.search(r"<nav\b[^>]*aria-label=", html) is not None
          or "<nav" not in html,
          f"{rel}: <nav> sin aria-label")
    check(re.search(r'<meta name="description" content="[^"]+"', html) is not None,
          f"{rel}: falta <meta name=\"description\"> con contenido")
    if "/es/" in rel or rel.endswith("es/index.html") or "/en/" in rel:
        pass

for lang in ("es", "en"):
    index = os.path.join(public, lang, "index.html")
    if not os.path.isfile(index):
        continue
    html = read(index)
    current = re.search(r'<a href="[^"]*"[^>]*aria-current="page"[^>]*>', html)
    check(current is not None, f"{lang}/index.html: no hay aria-current=\"page\"")
    if current:
        check(f"/{lang}/" in current.group(0),
              f"{lang}/index.html: aria-current no está en el enlace del idioma actual")
    # Solo un enlace de idioma debe llevar aria-current
    check(len(re.findall(r'aria-current="page"', html)) == 1,
          f"{lang}/index.html: hay más de un aria-current=\"page\"")

# --- 5. Tarjetas: solo el título es enlace ----------------------------------
for lang in ("es", "en"):
    index = os.path.join(public, lang, "index.html")
    if not os.path.isfile(index):
        continue
    html = read(index)
    cards = re.findall(r'<li class="post-card">.*?</li>', html, re.S)
    check(cards, f"{lang}/index.html: no se encontraron tarjetas de post")
    for card in cards:
        links = re.findall(r"<a\b[^>]*>(.*?)</a>", card, re.S)
        check(len(links) == 1, f"{lang}/index.html: la tarjeta tiene {len(links)} enlaces (debe tener 1)")
        for link in links:
            check("<p" not in link,
                  f"{lang}/index.html: el enlace de la tarjeta envuelve texto que no es el título")
        heading = re.search(r"<h2>(.*?)</h2>", card, re.S)
        check(heading is not None and "<a " in heading.group(1),
              f"{lang}/index.html: el <h2> de la tarjeta no contiene el enlace al post")
        check(re.search(r'<time datetime="\d{4}-\d{2}-\d{2}"', card) is not None,
              f"{lang}/index.html: la fecha no usa <time datetime=\"YYYY-MM-DD\">")

# --- 6. Extractos limpios ---------------------------------------------------
for lang in ("es", "en"):
    index = os.path.join(public, lang, "index.html")
    if not os.path.isfile(index):
        continue
    html = read(index)
    for summary in re.findall(r'<p class="summary">(.*?)</p>', html, re.S):
        check("{{" not in summary,
              f"{lang}/index.html: el extracto conserva un marcador de plantilla: {summary[:60]}")
        check("](" not in summary,
              f"{lang}/index.html: el extracto conserva Markdown sin renderizar: {summary[:60]}")
        check(not re.match(r"^[\d\s]+[A-ZÁÉÍÓÚÑ]", summary),
              f"{lang}/index.html: el extracto arranca con la numeración de secciones: {summary[:40]}")

# --- 7. Página raíz: selector de idioma --------------------------------------
root_index = os.path.join(public, "index.html")
check(os.path.isfile(root_index), "index.html: no se generó la página raíz")
if os.path.isfile(root_index):
    html = read(root_index)
    check(re.search(r"<html[^>]*\blang=", html) is not None,
          "index.html: <html> sin atributo lang")
    check(f"{base}/es/" in html and f"{base}/en/" in html,
          "index.html: falta el enlace a /es/ o /en/")
    check("http-equiv=\"refresh\"" not in html,
          "index.html: aún fuerza un único idioma con meta refresh")

# --- 8. Enlaces de sección con nombre accesible ------------------------------
for page in html_pages():
    html = read(page)
    rel = os.path.relpath(page, public)
    for nav in re.findall(r'<nav class="progress-nav">(.*?)</nav>', html, re.S):
        for link in re.findall(r"<a\b[^>]*>", nav):
            check("aria-label=" in link,
                  f"{rel}: enlace de sección sin aria-label: {link}")

# --- 9. Marcadores de sección con texto para lectores de pantalla ------------
def marker_bodies(html):
    """Devuelve el HTML completo de cada <span class="progress-marker">..</span>."""
    bodies = []
    # pandoc reordena los atributos: el id puede ir antes de la clase.
    for match in re.finditer(r'<span[^>]*class="progress-marker"[^>]*>', html):
        pos = match.start()
        depth = 0
        i = pos
        while i < len(html):
            next_open = html.find("<span", i)
            next_close = html.find("</span>", i)
            if next_close == -1:
                break
            if next_open != -1 and next_open < next_close:
                depth += 1
                i = next_open + len("<span")
                continue
            depth -= 1
            i = next_close + len("</span>")
            if depth == 0:
                bodies.append(html[pos:i])
                break
    return bodies


for page in html_pages():
    html = read(page)
    rel = os.path.relpath(page, public)
    for marker in marker_bodies(html):
        check("visually-hidden" in marker,
              f"{rel}: el marcador de sección no ofrece texto alternativo")

# --- 10. Contraste de los colores de acento ---------------------------------
def _lin(c):
    c = c / 255
    return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4


def luminance(hex_color):
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * _lin(r) + 0.7152 * _lin(g) + 0.0722 * _lin(b)


def contrast(fg, bg):
    a, b = sorted((luminance(fg), luminance(bg)), reverse=True)
    return (a + 0.05) / (b + 0.05)


def css_var(name, scope=""):
    pattern = re.escape(name) + r"\s*:\s*(#[0-9a-fA-F]{3,8})"
    m = re.search(pattern, scope)
    return m.group(1) if m else None


light = css[: css.find("prefers-color-scheme: dark")] if "prefers-color-scheme: dark" in css else css
dark = css[css.find("prefers-color-scheme: dark"):] if "prefers-color-scheme: dark" in css else ""

light_accent = css_var("--accent", light)
light_card = css_var("--card-bg", light)
if light_accent and light_card:
    ratio = contrast(light_accent, light_card)
    check(ratio >= 4.5, f"style.css: --accent {light_accent} sobre {light_card} da {ratio:.2f}:1 (mínimo 4.5:1)")

dark_accent = css_var("--accent", dark)
dark_card = css_var("--card-bg", dark)
if dark_accent and dark_card:
    ratio = contrast(dark_accent, dark_card)
    check(ratio >= 4.5, f"style.css: --accent {dark_accent} sobre {dark_card} da {ratio:.2f}:1 (mínimo 4.5:1)")

# --- 11. La salida no arrastra posts borrados -------------------------------
for lang in ("es", "en"):
    built = set()
    posts_dir = os.path.join(public, lang, "posts")
    if os.path.isdir(posts_dir):
        built = {name for name in os.listdir(posts_dir) if name.endswith(".html")}
    expected = slug_posts(os.path.join("content", "posts", lang))
    stale = built - expected
    check(not stale, f"public/{lang}/posts: quedan archivos de posts que ya no existen: {sorted(stale)}")

# --- Resultado ---------------------------------------------------------------
if errors:
    for err in errors:
        print(f"✗ {err}", file=sys.stderr)
    print(f"\n{len(errors)} problema(s) de accesibilidad", file=sys.stderr)
    sys.exit(1)

print("✓ Accesibilidad estática correcta")
PY

# --- 12. El extracto no pierde la prosa que comparte línea con un marcador ---
FIX="${OUT}/fixture"
mkdir -p "${FIX}/content/es"
cat > "${FIX}/content/es/2026-01-01-fixture.md" <<'EOF'
---
title: "Fixture"
date: 2026-01-01
---

<span class="progress-marker" id="s1"><span class="visually-hidden">Sección 1 de 1</span><span aria-hidden="true">⸻ 1/1 ⸻</span></span> Texto pegado al marcador.
EOF

CONTENT_DIR="${FIX}/content" OUTPUT_DIR="${FIX}/out" ./scripts/build.sh build > "${OUT}/fixture.log"

python3 - "${FIX}/out" <<'PY'
import os
import re
import sys

out = sys.argv[1]
index = os.path.join(out, "es", "index.html")
if not os.path.isfile(index):
    raise SystemExit(f"✗ no se generó el índice del fixture: {index}")

with open(index, encoding="utf-8") as fh:
    html = fh.read()

summaries = re.findall(r'<p class="summary">(.*?)</p>', html, re.S)
if not summaries:
    raise SystemExit("✗ el fixture no produjo ningún extracto")

summary = summaries[0]
if "Texto pegado al marcador" not in summary:
    raise SystemExit(f"✗ el extracto perdió la prosa junto al marcador: {summary!r}")

print("✓ El extracto conserva la prosa que comparte línea con un marcador")
PY
