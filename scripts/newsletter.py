#!/usr/bin/env python3
"""Núcleo del newsletter: convierte ediciones Markdown en HTML apto para email.

Front matter de la edición:
    subject: "Asunto del email"     (obligatorio)
    description: "Vista previa"      (opcional, para el listado de Buttondown)
    lang: es                          (opcional, por defecto es)
    date: 2026-12-04                  (opcional; por defecto, hoy)
"""
from __future__ import annotations

import datetime as dt
import json
import os
import re
import subprocess

FRONT_MATTER_RE = re.compile(r"^---\s*\n(.*?)\n---\s*\n", re.S)

# Ledger de ediciones enviadas. Vive en el repo (versionado) para que la
# proteccion contra duplicados sobreviva a los runners efimeros de CI.
DEFAULT_STATE_FILE = "content/newsletter/sent.json"


def state_file() -> str:
    """Ruta del ledger: variable de entorno o la versionada en el repo."""
    return os.environ.get("NEWSLETTER_STATE_FILE") or DEFAULT_STATE_FILE


def load_state(path: str | None = None) -> dict:
    path = path or state_file()
    if os.path.isfile(path):
        try:
            with open(path, encoding="utf-8") as fh:
                data = json.load(fh)
        except (OSError, json.JSONDecodeError):
            return {"sent": []}
        if isinstance(data, dict) and isinstance(data.get("sent"), list):
            return data
    return {"sent": []}


def record_sent(edition: str, path: str | None = None) -> None:
    """Añade una edición al ledger y lo escribe (idempotente)."""
    path = path or state_file()
    state = load_state(path)
    sent = state.setdefault("sent", [])
    if edition not in sent:
        sent.append(edition)
    directory = os.path.dirname(path)
    if directory:
        os.makedirs(directory, exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(state, fh, ensure_ascii=False, indent=2)
        fh.write("\n")


def parse_front_matter(text: str) -> tuple[dict[str, str], str]:
    match = FRONT_MATTER_RE.match(text)
    if not match:
        return {}, text
    meta: dict[str, str] = {}
    for line in match.group(1).splitlines():
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        meta[key.strip().lower()] = value.strip().strip('"').strip("'")
    return meta, text[match.end():]


def render_html(body: str) -> str:
    """Markdown -> HTML (los clientes de email no leen <style>, así que va plano)."""
    proc = subprocess.run(
        ["pandoc", "-f", "markdown", "-t", "html", "--wrap=none"],
        input=body,
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        raise SystemExit(f"pandoc falló: {proc.stderr.strip()}")
    return proc.stdout.strip()


def edition_id(path: str) -> str:
    return os.path.splitext(os.path.basename(path))[0]


def build(path: str, out_dir: str) -> dict:
    """Construye la edición y escribe <out>/<id>.html y <out>/<id>.json."""
    with open(path, encoding="utf-8") as fh:
        text = fh.read()

    meta, body = parse_front_matter(text)
    subject = meta.get("subject") or meta.get("title")
    if not subject:
        raise SystemExit(f"{path}: falta 'subject' en el front matter")

    lang = meta.get("lang", "es")
    date = meta.get("date") or dt.date.today().isoformat()
    html = render_html(body)

    os.makedirs(out_dir, exist_ok=True)
    ident = edition_id(path)
    html_path = os.path.join(out_dir, f"{ident}.html")
    with open(html_path, "w", encoding="utf-8") as fh:
        fh.write(html)

    payload = {
        "id": ident,
        "subject": subject,
        "description": meta.get("description", ""),
        "lang": lang,
        "date": date,
        "html": html,
        "html_path": html_path,
    }
    with open(os.path.join(out_dir, f"{ident}.json"), "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=2)

    return payload
