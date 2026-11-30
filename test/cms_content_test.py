"""Regression tests for normal CMS saves and useful content validation."""

import importlib.util
import shutil
import tempfile
import unittest
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location("cms_check", ROOT / "bin/check_cms_config.py")
cms_check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cms_check)


class CmsContentTest(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        config = yaml.safe_load((ROOT / ".pages.yml").read_text())
        shutil.copy(ROOT / ".pages.yml", self.root / ".pages.yml")

        def copy_targets(items):
            for item in items:
                if item["type"] == "group":
                    copy_targets(item["items"])
                    continue
                source = ROOT / item["path"]
                target = self.root / item["path"]
                target.parent.mkdir(parents=True, exist_ok=True)
                if source.is_dir():
                    shutil.copytree(source, target, dirs_exist_ok=True)
                else:
                    shutil.copy(source, target)

        copy_targets(config["content"])
        for media in config["media"]:
            shutil.copytree(ROOT / media["input"], self.root / media["input"], dirs_exist_ok=True)

    def test_cms_yaml_reserialization_and_circle_checkbox_do_not_break_saves(self):
        path = self.root / "_pages/about.md"
        _, frontmatter, body = path.read_text().split("---", 2)
        data = yaml.safe_load(frontmatter)
        data["profile"]["image_circular"] = True
        data["profile"]["image"] = "/assets/img/chengcheng-yang.jpg"
        path.write_text("---\n" + yaml.safe_dump(data, allow_unicode=True, sort_keys=False, width=80) + "---\n" + body.lstrip())
        self.assertGreater(cms_check.validate(self.root)[0], 0)

    def test_replacing_an_upload_with_the_same_name_keeps_the_cms_reference_valid(self):
        path = self.root / "assets/img/chengcheng-yang.jpg"
        path.write_bytes(b"replacement upload")
        self.assertGreater(cms_check.validate(self.root)[0], 0)

    def test_missing_upload_has_a_useful_error(self):
        (self.root / "assets/img/chengcheng-yang.jpg").unlink()
        with self.assertRaisesRegex(ValueError, "Profile photo.*missing file"):
            cms_check.validate(self.root)

    def test_invalid_yaml_still_fails_validation(self):
        (self.root / "_data/social_links.yml").write_text("links: [not valid")
        with self.assertRaisesRegex(ValueError, "invalid YAML"):
            cms_check.validate(self.root)

    def test_invalid_checkbox_values_are_not_silently_treated_as_true(self):
        path = self.root / "_pages/about.md"
        path.write_text(path.read_text().replace("image_circular: true", 'image_circular: "false"'))
        with self.assertRaisesRegex(ValueError, "Circular photo.*checkbox"):
            cms_check.validate(self.root)


if __name__ == "__main__":
    unittest.main()
