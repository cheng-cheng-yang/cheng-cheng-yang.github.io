#!/usr/bin/env python3
"""Validate CMS content and uploads without imposing a serializer's formatting."""

import re
from pathlib import Path
from urllib.parse import unquote, urlsplit

import yaml

ROOT = Path(__file__).resolve().parents[1]


def load_document(path):
    text = path.read_text(encoding="utf-8")
    if path.suffix in {".md", ".markdown"}:
        match = re.match(r"\A---\r?\n(.*?)\r?\n---(?:\r?\n|$)", text, re.S)
        if not match:
            raise ValueError(f"{path}: missing page metadata (YAML frontmatter)")
        text = match[1]
    try:
        return yaml.safe_load(text)
    except yaml.YAMLError as error:
        raise ValueError(f"{path}: invalid YAML: {error}") from error


def check_fields(data, fields, label, root, media):
    if not fields:
        return
    if not isinstance(data, dict):
        raise ValueError(f"{label}: expected a content object")
    for field in fields:
        name = field["name"]
        if name == "body":
            continue
        value = data.get(name)
        field_label = f"{label} → {field.get('label', name)}"
        if value is None or value == "":
            if field.get("required"):
                raise ValueError(f"{field_label}: this field is required")
            continue
        if field["type"] == "object":
            check_fields(value, field.get("fields", []), field_label, root, media)
        elif field["type"] == "boolean" and not isinstance(value, bool):
            raise ValueError(f"{field_label}: use the checkbox (true or false)")
        elif field["type"] in {"image", "file"}:
            if not isinstance(value, str):
                raise ValueError(f"{field_label}: select a file from the media picker")
            url = urlsplit(value)
            if url.scheme in {"http", "https"} or url.netloc:
                continue
            path = unquote(url.path).removeprefix("/")
            library = media.get(field.get("options", {}).get("media"))
            if library and not value.startswith("/") and not path.startswith("assets/"):
                path = str(Path(library["input"]) / path)
            target = (root / path).resolve()
            if not target.is_relative_to(root.resolve()) or not target.is_file():
                raise ValueError(f"{field_label}: upload and select the missing file {value!r}")


def validate(root=ROOT):
    root = Path(root)
    config = load_document(root / ".pages.yml")
    media = {entry["name"]: entry for entry in config["media"]}
    names = set()
    count = 0

    def check(items):
        nonlocal count
        for item in items:
            name = item["name"]
            if name in names:
                raise ValueError(f"Duplicate CMS content name: {name}")
            names.add(name)
            if item["type"] == "group":
                check(item["items"])
                continue
            path = root / item["path"]
            if not path.exists():
                raise ValueError(f"Missing CMS target: {item['path']}")
            documents = (
                sorted([*path.glob("*.md"), *path.glob("*.markdown")])
                if item["type"] == "collection"
                else [path]
            )
            for document in documents:
                data = load_document(document)
                label = f"{item.get('label', name)} ({document.relative_to(root)})"
                if item.get("list"):
                    if not isinstance(data, list):
                        raise ValueError(f"{label}: expected a list of entries")
                    for index, entry in enumerate(data, 1):
                        check_fields(entry, item.get("fields", []), f"{label}, entry {index}", root, media)
                else:
                    check_fields(data, item.get("fields", []), label, root, media)
            count += 1

    check(config["content"])
    for library in media.values():
        if not (root / library["input"]).is_dir():
            raise ValueError(f"Missing upload directory: {library['input']}")
    if config["settings"]["content"]["merge"] is not True:
        raise ValueError("Keep unexposed site settings when saving CMS forms (content.merge must be true)")
    return count, len(media)


if __name__ == "__main__":
    targets, libraries = validate()
    print(f"Validated {targets} CMS targets, their content and uploads, and {libraries} media libraries.")
