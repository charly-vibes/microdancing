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
import os
import re
import subprocess

FRONT_MATTER_RE = re.compile(r"^---\s*\n(.*?)\n---\s*\n", re.S)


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
        json_dump(payload, fh)

    return payload


def json_dump(payload: dict, fh) -> None:
    import json

    json.dump(payload, fh, ensure_ascii=False, indent=2)
