#!/usr/bin/env bash
# Valida el pipeline del newsletter: render de la edición, modo simulación,
# registro de envíos (ledger) y rechazo de duplicados.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT

fail() { echo "✗ $1" >&2; exit 1; }
ok() { echo "✓ $1"; }

EDITION="${OUT}/2026-12-04.md"
cat > "$EDITION" <<'EOF'
---
subject: "Edición de prueba"
description: "Ejemplo local"
lang: es
date: 2026-12-04
---

Hola, esto es un **ejemplo** de edición con un [enlace](https://example.com).
EOF

# --- 1. Build de la edición --------------------------------------------------
python3 scripts/build-newsletter.py "$EDITION" --out "${OUT}/dist" > /dev/null \
    || fail "build-newsletter.py falló"
[ -f "${OUT}/dist/2026-12-04.html" ] || fail "no se generó el HTML de la edición"
[ -f "${OUT}/dist/2026-12-04.json" ] || fail "no se generó el JSON de la edición"
grep -q "<strong>ejemplo</strong>" "${OUT}/dist/2026-12-04.html" \
    || fail "el Markdown no se convirtió a HTML"
ok "build de la edición"

# --- 2. Modo simulación: no envía y no escribe el ledger --------------------
LEDGER="${OUT}/sent.json"
NEWSLETTER_STATE_FILE="$LEDGER" python3 scripts/send-newsletter.py "$EDITION" --out "${OUT}/dist" \
    | grep -q "SIMULACRO" || fail "el modo simulación no se announces"
[ ! -f "$LEDGER" ] || fail "el modo simulación no debe escribir el ledger"
ok "modo simulación no envía ni escribe el ledger"

# --- 3. Envío sin API key: falla con mensaje claro ---------------------------
if NEWSLETTER_STATE_FILE="$LEDGER" python3 scripts/send-newsletter.py "$EDITION" --out "${OUT}/dist" --publish \
        > "${OUT}/publish.log" 2>&1; then
    fail "el envío sin BUTTONDOWN_API_KEY debería fallar"
fi
grep -q "BUTTONDOWN_API_KEY" "${OUT}/publish.log" || fail "el error no menciona BUTTONDOWN_API_KEY"
ok "el envío sin secret falla con mensaje explícito"

# --- 4. El ledger bloquea el reenvío ----------------------------------------
printf '{"sent": ["2026-12-04"]}\n' > "$LEDGER"
if NEWSLETTER_STATE_FILE="$LEDGER" python3 scripts/send-newsletter.py "$EDITION" --out "${OUT}/dist" --publish \
        > "${OUT}/dup.log" 2>&1; then
    fail "una edición ya enviada no debería volver a enviarse"
fi
grep -q "ya fue enviada" "${OUT}/dup.log" || fail "el error no menciona el reenvío"
ok "el ledger bloquea el reenvío de una edición ya enviada"

# --- 5. El ledger es durable (archivo versionable) ---------------------------
LEDGER2="${OUT}/ledger/sent.json"
mkdir -p "${OUT}/ledger"
printf '{"sent": []}\n' > "$LEDGER2"
NEWSLETTER_STATE_FILE="$LEDGER2" python3 - <<'PY'
import os, sys
sys.path.insert(0, "scripts")
from newsletter import record_sent

record_sent("2026-12-04", os.environ["NEWSLETTER_STATE_FILE"])
state = open(os.environ["NEWSLETTER_STATE_FILE"], encoding="utf-8").read()
assert "2026-12-04" in state, state
PY
ok "el registro de envíos se escribe en un archivo versionable"

echo "Newsletter OK: edición, simulación, secret y ledger verificados."
