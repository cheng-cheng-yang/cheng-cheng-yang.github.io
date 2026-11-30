"""CMS regression cases use synthetic data, never the owner's live content."""

import importlib.util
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

        # The deployment separately validates the real site. Unit cases must not
        # depend on its text, filenames or optional display settings.
        config = {
            "settings": {"content": {"merge": True}},
            "media": [{"name": "images", "input": "assets/img", "output": "/assets/img"}],
            "content": [
                {
                    "name": "pages",
                    "type": "group",
                    "items": [
                        {
                            "name": "about",
                            "label": "About / Home",
                            "type": "file",
                            "path": "_pages/about.md",
                            "fields": [
                                {"name": "title", "type": "string", "required": True},
                                {
                                    "name": "profile",
                                    "type": "object",
                                    "fields": [
                                        {
                                            "name": "image",
                                            "label": "Profile photo",
                                            "type": "image",
                                            "options": {"media": "images"},
                                        }
                                    ],
                                },
                                {"name": "body", "type": "code"},
                            ],
                        }
                    ],
                },
                {
                    "name": "social-links",
                    "type": "file",
                    "path": "_data/social_links.yml",
                    "list": True,
                    "fields": [{"name": "url", "type": "string", "required": True}],
                },
            ],
        }
        self.write_yaml(".pages.yml", config)
        self.write_yaml("_data/social_links.yml", [{"url": "https://example.com/"}])
        self.photo = self.root / "assets/img/fixture-photo.jpg"
        self.photo.parent.mkdir(parents=True)
        self.photo.write_bytes(b"fixture upload")
        self.about = {"title": "Fixture page", "profile": {"image": "/assets/img/fixture-photo.jpg"}}
        self.write_about()

    def write_yaml(self, name, data):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(yaml.safe_dump(data, allow_unicode=True, sort_keys=False), encoding="utf-8")

    def write_about(self, body="A standalone test page."):
        path = self.root / "_pages/about.md"
        path.parent.mkdir(parents=True, exist_ok=True)
        frontmatter = yaml.safe_dump(self.about, allow_unicode=True, sort_keys=False, width=80)
        path.write_text("---\n" + frontmatter + "---\n" + body, encoding="utf-8")

    def assert_valid(self):
        self.assertEqual((2, 1), cms_check.validate(self.root))

    def test_editing_text_and_cms_yaml_reserialization_remain_valid(self):
        self.about["title"] = 'An updated title: "new text"'
        self.write_about("Hello and welcome! A new biography.\n\n---\n\nQuotes, colons: and 中文 are ordinary content.")
        self.assert_valid()

    def test_replacing_an_upload_with_the_same_name_keeps_the_reference_valid(self):
        self.photo.write_bytes(b"replacement upload")
        self.assert_valid()

    def test_changing_the_photo_filename_does_not_depend_on_the_original_file(self):
        replacement = self.photo.with_name("another-photo.png")
        replacement.write_bytes(b"new upload")
        self.photo.unlink()
        self.about["profile"]["image"] = "/assets/img/another-photo.png"
        self.write_about()
        self.assert_valid()

    def test_optional_photo_can_be_removed(self):
        self.about.pop("profile")
        self.photo.unlink()
        self.write_about()
        self.assert_valid()

    def test_missing_upload_has_a_useful_error(self):
        self.photo.unlink()
        with self.assertRaisesRegex(ValueError, "Profile photo.*missing file"):
            cms_check.validate(self.root)

    def test_invalid_yaml_still_fails_validation(self):
        (self.root / "_data/social_links.yml").write_text("links: [not valid", encoding="utf-8")
        with self.assertRaisesRegex(ValueError, "invalid YAML"):
            cms_check.validate(self.root)


if __name__ == "__main__":
    unittest.main()
