#!/usr/bin/env python3
"""Envía una edición del newsletter a los suscriptores de Buttondown.

Uso:
    scripts/send-newsletter.py content/newsletter/2026-12-04.md            # simulacro
    scripts/send-newsletter.py content/newsletter/2026-12-04.md --publish   # envío real

Por defecto NO envía nada: imprime el payload que se enviaría. El envío real
exige BUTTONDOWN_API_KEY en el entorno y el flag --publish.

Evita envíos duplicados guardando los ids ya enviados en .newsletter-state.json
(ignorado por git). Endpoint de Buttondown:
POST https://api.buttondown.email/v1/emails  (Authorization: Token <API_KEY>)
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from newsletter import build  # noqa: E402  (import deliberado del script vecino)

API_URL = "https://api.buttondown.email/v1/emails"
STATE_FILE = ".newsletter-state.json"


def load_state() -> dict:
    if os.path.isfile(STATE_FILE):
        with open(STATE_FILE, encoding="utf-8") as fh:
            return json.load(fh)
    return {"sent": []}


def save_state(state: dict) -> None:
    with open(STATE_FILE, "w", encoding="utf-8") as fh:
        json.dump(state, fh, ensure_ascii=False, indent=2)


def request_body(payload: dict) -> dict:
    return {
        "subject": payload["subject"],
        "body": payload["html"],
        "description": payload["description"] or payload["subject"],
        "status": "about_to_send",
    }


def send(payload: dict, api_key: str) -> dict:
    body = json.dumps(request_body(payload)).encode("utf-8")
    request = urllib.request.Request(
        API_URL,
        data=body,
        method="POST",
        headers={
            "Authorization": f"Token {api_key}",
            "Content-Type": "application/json",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return {"status": response.status, "body": response.read().decode("utf-8", "replace")}
    except urllib.error.HTTPError as err:
        detail = err.read().decode("utf-8", "replace")
        raise SystemExit(f"Buttondown respondió {err.code}: {detail}")
    except urllib.error.URLError as err:
        raise SystemExit(f"no se pudo contactar a Buttondown: {err.reason}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("edition", help="ruta del Markdown de la edición")
    parser.add_argument("--out", default="dist/newsletter", help="directorio de salida")
    parser.add_argument("--publish", action="store_true",
                        help="envía de verdad (requiere BUTTONDOWN_API_KEY)")
    args = parser.parse_args()

    if not os.path.isfile(args.edition):
        raise SystemExit(f"no existe la edición: {args.edition}")

    payload = build(args.edition, args.out)
    state = load_state()

    if payload["id"] in state.get("sent", []):
        raise SystemExit(f"la edición {payload['id']} ya fue enviada: se aborta para no duplicar")

    if not args.publish:
        body = request_body(payload)
        preview = {**body, "body": body["body"][:200] + "…"}
        print("SIMULACRO (no se envía nada). Payload para Buttondown:")
        print(json.dumps(preview, ensure_ascii=False, indent=2))
        print(f"\nPara enviarla: scripts/send-newsletter.py {args.edition} --publish")
        return 0

    api_key = os.environ.get("BUTTONDOWN_API_KEY", "").strip()
    if not api_key:
        raise SystemExit("falta BUTTONDOWN_API_KEY en el entorno")

    result = send(payload, api_key)
    state.setdefault("sent", []).append(payload["id"])
    save_state(state)
    print(f"enviada: {payload['id']} ({result['status']})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
