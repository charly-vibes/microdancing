#!/usr/bin/env python3
"""Resumen en texto plano de un post: las primeras N palabras de prosa real.

Filtra a nivel de ELEMENTO (no de línea): la navegación de secciones y los
marcadores de progreso se quitan del HTML, pero el texto que comparte línea
con ellos se conserva. También descarta el front matter y el H1 que repite el
título, y limpia los marcadores de nota al pie.

Uso: scripts/post_summary.py <post.md> [palabras] [título]
"""
from __future__ import annotations

import re
import subprocess
import sys

FRONT_MATTER_RE = re.compile(r"^---\s*\n(.*?)\n---\s*\n", re.S)
FOOTNOTE_REF_RE = re.compile(r"\[\^[^\]]*\]")
# Referencia a nota al pie numerada: va pegada a la palabra ("entiende[1]").
# Un "[1994]" suelto en el texto no se toca.
FOOTNOTE_NUM_RE = re.compile(r"(?<=\w)\[\d+\]")


def strip_front_matter(text: str) -> str:
    match = FRONT_MATTER_RE.match(text)
    return text[match.end():] if match else text


def remove_element(text: str, tag: str, marker: str) -> str:
    """Quita el elemento <tag ... marker ...> ... </tag> (anidamiento contado)."""
    open_re = re.compile(rf"<{tag}(\s|>)", re.IGNORECASE)
    close = f"</{tag}>"
    out = text
    while True:
        match = open_re.search(out)
        if not match:
            return out
        start = match.start()
        # el atributo que identifica el elemento
        attr_end = out.find(">", start)
        attrs = out[start:attr_end] if attr_end != -1 else out[start:]
        if marker not in attrs:
            # no es el elemento buscado: seguir después de esta apertura
            rest = out[match.end():]
            rest = remove_element(rest, tag, marker)
            return out[:match.end()] + rest
        depth = 0
        pos = start
        open_tag = f"<{tag}"
        while pos < len(out):
            next_open = out.find(open_tag, pos)
            next_close = out.find(close, pos)
            if next_close == -1:
                return out[:start] + out[start:]
            if next_open != -1 and next_open < next_close:
                depth += 1
                pos = next_open + len(open_tag)
                continue
            depth -= 1
            pos = next_close + len(close)
            if depth == 0:
                break
        out = out[:start] + out[pos:]


def strip_leading_title(text: str, title: str) -> str:
    """Quita el primer encabezado si repite el título del post."""
    lines = text.split("\n")
    for index, line in enumerate(lines):
        if not line.strip():
            continue
        if line.startswith("# "):
            heading = line[2:].strip()
            if not title or heading == title:
                del lines[index]
                if index < len(lines) and not lines[index].strip():
                    del lines[index]
            break
        break
    return "\n".join(lines)


def to_plain(markdown: str) -> str:
    proc = subprocess.run(
        ["pandoc", "-f", "markdown", "-t", "plain", "--wrap=none"],
        input=markdown,
        text=True,
        capture_output=True,
        check=False,
    )
    if proc.returncode != 0:
        raise SystemExit(f"pandoc falló: {proc.stderr.strip()}")
    return proc.stdout


def summarize(path: str, words: int, title: str) -> str:
    with open(path, encoding="utf-8") as fh:
        text = fh.read()

    body = strip_front_matter(text)
    body = remove_element(body, "nav", "progress-nav")
    body = remove_element(body, "span", "progress-marker")
    body = strip_leading_title(body, title)

    plain = to_plain(body)
    plain = FOOTNOTE_REF_RE.sub("", plain)
    plain = FOOTNOTE_NUM_RE.sub("", plain)
    plain = re.sub(r"\s+", " ", plain).strip()

    tokens = [token for token in plain.split(" ") if token]
    if not tokens:
        return ""
    truncated = len(tokens) > words
    kept = tokens[:words]
    summary = " ".join(kept)
    return summary + ("…" if truncated else "")


def main() -> int:
    if len(sys.argv) < 2:
        raise SystemExit(__doc__)
    path = sys.argv[1]
    words = int(sys.argv[2]) if len(sys.argv) > 2 else 40
    title = sys.argv[3] if len(sys.argv) > 3 else ""
    print(summarize(path, words, title))
    return 0


if __name__ == "__main__":
    sys.exit(main())
