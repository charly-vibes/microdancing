#!/usr/bin/env bash
# Valida los feeds RSS generados: XML bien formado, items completos, links absolutos,
# links de descubrimiento y casos límite (fechas inválidas, caracteres especiales).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

BASE="/microdancing"
SITE="https://charly-vibes.github.io"

# --- 1. Build real y validación del feed -------------------------------------
OUTPUT_DIR="${OUT}/public" BASE_PATH="$BASE" ./scripts/build.sh build > "${OUT}/build.log"

python3 - "${OUT}/public" "${SITE}" "${BASE}" <<'PY'
import sys, os, glob, re, xml.etree.ElementTree as ET

public, site, base = sys.argv[1], sys.argv[2], sys.argv[3]
errors = []

def check(cond, msg):
    if not cond:
        errors.append(msg)

for lang in ("es", "en"):
    feed = os.path.join(public, lang, "rss.xml")
    check(os.path.isfile(feed), f"falta el feed {feed}")
    if not os.path.isfile(feed):
        continue

    root = ET.parse(feed).getroot()          # falla si el XML no es válido
    check(root.tag == "rss", f"{feed}: la raíz no es <rss>")
    channel = root.find("channel")
    check(channel is not None, f"{feed}: falta <channel>")
    if channel is None:
        continue

    for tag in ("title", "link", "description", "language", "lastBuildDate"):
        check(channel.find(tag) is not None, f"{feed}: falta <{tag}> en el canal")
    check(channel.findtext("title") == "microdancing",
          f"{feed}: título de canal inesperado: {channel.findtext('title')!r}")

    items = channel.findall("item")
    expected = len(glob.glob(os.path.join("content", "posts", lang, "*.md")))
    check(len(items) == expected, f"{feed}: {len(items)} items, se esperaban {expected}")

    for item in items:
        title = item.findtext("title")
        link = item.findtext("link")
        guid = item.findtext("guid")
        pubdate = item.findtext("pubDate")
        desc = item.findtext("description")
        check(bool(title), f"{feed}: item sin título")
        check(bool(link) and link.startswith(site + base), f"{feed}: link no absoluto: {link!r}")
        check(guid == link, f"{feed}: guid no coincide con link: {guid!r}")
        check(bool(pubdate), f"{feed}: item sin pubDate: {title!r}")
        check(bool(pubdate) and re.match(

            r"^[A-Z][a-z]{2}, \d{2} [A-Z][a-z]{2} \d{4} 00:00:00 \+0000$", pubdate),
            f"{feed}: pubDate no está en formato RFC 822: {pubdate!r}")
        check(bool(desc), f"{feed}: item sin description: {title!r}")

    # Invariante: toda <category> presente declara el host de site-url.
    host = re.sub(r"^[A-Za-z][A-Za-z0-9+.-]*://", "", site).split("/")[0]
    for item in items:
        cat = item.find("category")
        if cat is not None:
            check(cat.get("domain") == host,
                  f"{feed}: category con domain inesperado: {cat.get('domain')!r} (esperado {host!r})")

    # Descubrimiento del feed en la página índice
    index = os.path.join(public, lang, "index.html")
    check(os.path.isfile(index), f"falta {index}")
    if os.path.isfile(index):
        html = open(index, encoding="utf-8").read()
        check('type="application/rss+xml"' in html, f"{index}: sin link rel=alternate RSS")
        check(f"{base}/{lang}/rss.xml" in html, f"{index}: no apunta al feed de {lang}")

# Feed raíz: mismo contenido que el español, con self-link propio
root_feed = os.path.join(public, "feed.xml")
check(os.path.isfile(root_feed), "falta el feed raíz feed.xml")
if os.path.isfile(root_feed):
    ch = ET.parse(root_feed).getroot().find("channel")
    check(ch is not None, "feed.xml: falta <channel>")
    if ch is not None:
        self_link = ch.find("{http://www.w3.org/2005/Atom}link")
        check(self_link is not None and self_link.get("href", "").endswith("/feed.xml"),
              "feed.xml: el atom:link rel=self no apunta a /feed.xml")

if errors:
    print("FALLAS:")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)
print("RSS OK: feeds válidos, items completos y links de descubrimiento presentes.")
PY

# --- 2. Casos límite con contenido de prueba ---------------------------------
FIX="${OUT}/fixtures"
mkdir -p "${FIX}/es"

cat > "${FIX}/es/2026-01-01-especiales.md" <<'EOF'
---
title: "C++ & más <números>"
date: 2026-01-01
---
# C++ & más <números>

Un párrafo con & ampersand y <etiquetas> sueltas.
EOF

printf -- '---\ntitle: "Con\ttabulador"\ndate: 2026-01-02\n---\n\n# Con tabulador\n\nTexto normal.\n' \
    > "${FIX}/es/2026-01-02-tabulador.md"

printf -- '---\ntitle: "Solo encabezado"\ndate: 2026-01-03\n---\n# Solo encabezado\n' \
    > "${FIX}/es/2026-01-03-solo-encabezado.md"

cat > "${FIX}/es/2026-01-04-serie-a.md" <<'EOF'
---
title: "Serie A"
date: 2026-01-04
series: nombre-serie
series_order: 1
---

Contenido de la parte A.
EOF

cat > "${FIX}/es/2026-01-05-serie-b.md" <<'EOF'
---
title: "Serie B"
date: 2026-01-05
series: nombre-serie
series_order: 2
---

Contenido de la parte B.
EOF

CONTENT_DIR="$FIX" OUTPUT_DIR="${OUT}/fx" BASE_PATH="$BASE" ./scripts/build.sh build > "${OUT}/fixtures.log" 2>&1

python3 - "${OUT}/fx/es/rss.xml" <<'PY'
import sys, xml.etree.ElementTree as ET

feed = sys.argv[1]
errors = []
raw = open(feed, encoding="utf-8").read()
root = ET.fromstring(raw)
items = {i.findtext("title"): i for i in root.find("channel").findall("item")}

def check(cond, msg):
    if not cond:
        errors.append(msg)

check("C++ & más <números>" in items, f"el título con & y <> no se conservó: {list(items)}")
special = items.get("C++ & más <números>")
if special is not None:
    check("Un párrafo con & ampersand" in (special.findtext("description") or ""),
          "la descripción no conservó el ampersand")
check("Con tabulador" in items, f"el tabulador no se normalizó: {list(items)}")
heading = items.get("Solo encabezado")
if heading is not None:
    check((heading.findtext("description") or "") == "Solo encabezado",
          "un post sin prosa debe usar el título como descripción")
# Categoría de serie: items con serie la llevan (fallback capitalizado); los
# items sin serie no la llevan.
for t in ("Serie A", "Serie B"):
    it = items.get(t)
    check(it is not None, f"falta el item {t}")
    if it is not None:
        cat = it.find("category")
        check(cat is not None, f"{t}: item con serie sin <category>")
        if cat is not None:
            check(cat.get("domain") == "charly-vibes.github.io",
                  f"{t}: domain de category inesperado: {cat.get('domain')!r}")
            check(cat.text == "Nombre Serie",
                  f"{t}: texto de category inesperado: {cat.text!r}")
for t, it in items.items():
    if t not in ("Serie A", "Serie B"):
        check(it.find("category") is None,
              f"{t}: item sin serie lleva <category>")
# El XML crudo debe llevar los caracteres escapados (& no puede ir suelto)
check("<números>" not in raw, "el XML crudo contiene '<' sin escapar")
check("&amp; más" in raw, "el XML crudo no escapa el ampersand")

if errors:
    print("FALLAS (casos límite):")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)
print("Casos límite OK: escapado, tabuladores y posts sin prosa.")
PY

# --- 2b. El texto de category se escapa como XML ----------------------------
# Con la clave series-<id> en el metadata, el nombre visible viaja al feed:
# una serie con & y <> debe producir XML válido.
TPLFX="${OUT}/tpl-fx"
cp -R "${ROOT}/templates" "${TPLFX}"
printf '%s\n' 'series-nombre-serie: "Serie & <Prueba>"' >> "${TPLFX}/metadata-es.yaml"
CONTENT_DIR="$FIX" OUTPUT_DIR="${OUT}/fx2" BASE_PATH="$BASE" TEMPLATE_DIR="${TPLFX}" \
    ./scripts/build.sh build > "${OUT}/fixtures2.log" 2>&1

python3 - "${OUT}/fx2/es/rss.xml" <<'PY'
import sys, xml.etree.ElementTree as ET

feed = sys.argv[1]
raw = open(feed, encoding="utf-8").read()
root = ET.fromstring(raw)
cats = [c for i in root.find("channel").findall("item") for c in i.findall("category")]
errors = []

def check(cond, msg):
    if not cond:
        errors.append(msg)

check(len(cats) == 2, f"se esperaban 2 <category> y hay {len(cats)}")
for c in cats:
    check(c.text == "Serie & <Prueba>",
          f"texto de category inesperado: {c.text!r}")
check("&amp; " in raw, "el XML crudo no escapa el ampersand de la category")
check("<Prueba>" not in raw, "el XML crudo contiene '<' sin escapar")

if errors:
    print("FALLAS (escape de category):")
    for e in errors:
        print(f"  - {e}")
    sys.exit(1)
print("Escape de category OK.")
PY

# --- 3. Errores: deben fallar con mensaje claro ------------------------------
expect_failure() {
    local file="$1" label="$2" pattern="$3"
    rm -rf "${FIX}/bad"
    mkdir -p "${FIX}/bad/es"
    cp "$file" "${FIX}/bad/es/"
    if CONTENT_DIR="${FIX}/bad" OUTPUT_DIR="${OUT}/bad" ./scripts/build.sh feed es > "${OUT}/bad.log" 2>&1; then
        echo "FALLAS: se esperaba error para ${label} y el build terminó bien" >&2
        exit 1
    fi
    if ! grep -q "$pattern" "${OUT}/bad.log"; then
        echo "FALLAS: el error de ${label} no menciona '${pattern}':" >&2
        cat "${OUT}/bad.log" >&2
        exit 1
    fi
}

printf -- '---\ntitle: "Sin fecha"\n---\n\n# Sin fecha\n\nTexto.\n' > "${OUT}/sin-fecha.md"
printf -- '---\ntitle: "Fecha mala"\ndate: 2026-13-45\n---\n\n# Fecha mala\n\nTexto.\n' > "${OUT}/fecha-mala.md"
printf -- '---\ntitle: "Fecha imposible"\ndate: 2026-02-30\n---\n\n# Fecha imposible\n\nTexto.\n' > "${OUT}/fecha-imposible.md"

expect_failure "${OUT}/sin-fecha.md" "post sin fecha" "post sin fecha"
expect_failure "${OUT}/fecha-mala.md" "fecha inválida" "fecha inválida"
expect_failure "${OUT}/fecha-imposible.md" "fecha inexistente" "fecha inválida"

echo "Errores OK: fechas inválidas fallan con mensaje explícito."
