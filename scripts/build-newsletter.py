#!/usr/bin/env python3
"""Convierte una edición del newsletter (Markdown) en HTML apto para email.

Uso:
    scripts/build-newsletter.py content/newsletter/2026-12-04.md [--out dist/newsletter]

Salida: <out>/<id>.html y <out>/<id>.json con los metadatos y el cuerpo.
"""
from __future__ import annotations

import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from newsletter import build  # noqa: E402  (import deliberado del script vecino)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("edition", help="ruta del Markdown de la edición")
    parser.add_argument("--out", default="dist/newsletter", help="directorio de salida")
    args = parser.parse_args()

    if not os.path.isfile(args.edition):
        raise SystemExit(f"no existe la edición: {args.edition}")

    payload = build(args.edition, args.out)
    print(json.dumps({k: v for k, v in payload.items() if k != "html"}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
