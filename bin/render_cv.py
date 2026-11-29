#!/usr/bin/env python3
"""Adapt al-folio's web CV fields to RenderCV without changing their source."""

from pathlib import Path
import subprocess
import tempfile

import yaml


ROOT = Path(__file__).resolve().parents[1]


def main():
    source = ROOT / "_data/cv.yml"
    settings = ROOT / "assets/rendercv/settings.yaml"
    if not source.is_file():
        raise FileNotFoundError(f"Missing CV source: {source}")
    if not settings.is_file():
        raise FileNotFoundError(f"Missing RenderCV settings: {settings}")

    document = yaml.safe_load(source.read_text(encoding="utf-8"))
    cv = document["cv"]
    label = cv.pop("label", None)
    if label:
        cv.setdefault("headline", label)
    summary = cv.pop("summary", None)
    sections = cv.setdefault("sections", {})
    if summary:
        profile = [{"bullet": summary}, *sections.pop("Research Profile", [])]
        sections = {"Research Profile": profile, **sections}
        cv["sections"] = sections

    for entry in sections.get("Education", []):
        entry.setdefault("area", "")
    for entry in sections.get("Awards", []):
        entry.setdefault("authors", [entry["awarder"]] if entry.get("awarder") else [])

    # RenderCV resolves design and output paths relative to the input file.
    # Keeping this temporary input beside cv.yml preserves the existing settings.
    temporary = None
    try:
        with tempfile.NamedTemporaryFile(
            mode="w",
            encoding="utf-8",
            prefix=".rendercv-",
            suffix=".yml",
            dir=source.parent,
            delete=False,
        ) as handle:
            temporary = Path(handle.name)
            yaml.safe_dump(document, handle, sort_keys=False, allow_unicode=True)
        subprocess.run(
            ["rendercv", "render", str(temporary), "--settings", str(settings)],
            cwd=ROOT,
            check=True,
        )
        for generated in (ROOT / "assets/rendercv/rendercv_output").glob("*.typ"):
            generated.unlink()
    finally:
        if temporary is not None:
            temporary.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
