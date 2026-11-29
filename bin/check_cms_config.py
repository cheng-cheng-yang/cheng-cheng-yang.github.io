#!/usr/bin/env python3
"""Check that every Pages CMS content target exists and identities are unique."""

from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
config = yaml.safe_load((ROOT / ".pages.yml").read_text())
names = set()
count = 0


def check(items):
    global count
    for item in items:
        name = item["name"]
        assert name not in names, f"Duplicate content name: {name}"
        names.add(name)
        if item["type"] == "group":
            check(item["items"])
            continue
        path = ROOT / item["path"]
        assert path.exists(), f"Missing CMS target: {item['path']}"
        if item.get("list"):
            assert isinstance(yaml.safe_load(path.read_text()), list), f"Expected a list: {path}"
        count += 1


check(config["content"])
for media in config["media"]:
    assert (ROOT / media["input"]).is_dir(), f"Missing upload directory: {media['input']}"
assert config["settings"]["content"]["merge"] is True, "Keep unexposed al-folio configuration keys"
print(f"Validated {count} CMS targets and {len(config['media'])} media libraries.")
