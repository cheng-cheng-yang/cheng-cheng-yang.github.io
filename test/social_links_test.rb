# frozen_string_literal: true

require "minitest/autorun"
require "jekyll"
require_relative "../_plugins/social_links"

class SocialLinksTest < Minitest::Test
  def link(**extra)
    { "platform" => "linkedin", "url" => "https://www.linkedin.com/in/yangchengcheng4525", "enabled" => true }.merge(extra.transform_keys(&:to_s))
  end

  def test_enabled_icons_keep_their_full_links_and_order
    url = "https://scholar.google.com/citations?hl=en&user=Lhccq34AAAAJ"
    links = SiteSocialLinks.visible([link, link(platform: "google_scholar", url: url)])
    assert_equal %w[linkedin google_scholar], links.map { |item| item["platform"] }
    assert_equal url, links.last["url"]
    assert_equal "Google Scholar", links.last["label"]
  end

  def test_switch_hides_an_icon_without_removing_its_source_record
    source = link(enabled: false)
    assert_empty SiteSocialLinks.visible([source])
    assert_equal "https://www.linkedin.com/in/yangchengcheng4525", source["url"]
  end

  def test_plain_email_and_custom_label
    item = SiteSocialLinks.visible([link(platform: "email", url: "name@example.com", label: "Contact Me")]).first
    assert_equal "mailto:name@example.com", item["url"]
    assert_equal "Contact Me", item["label"]
  end

  def test_empty_unknown_and_unsafe_links_are_omitted
    assert_empty SiteSocialLinks.visible([link(url: ""), link(url: "javascript:alert(1)"), link(url: "//example.com"), link(platform: "unknown")])
  end

  def test_local_pdf_is_supported_when_explicitly_added_again
    item = SiteSocialLinks.visible([link(platform: "cv", url: "/assets/pdf/cv.pdf")]).first
    assert_equal "ai ai-cv", item["icon"]
    assert_equal "/assets/pdf/cv.pdf", item["url"]
  end

  def test_search_and_citation_metadata_follow_enabled_records
    links = SiteSocialLinks.visible([link, link(platform: "google_scholar", url: "https://scholar.google.com/citations?user=Lhccq34AAAAJ"), link(platform: "cv", url: "/assets/pdf/cv.pdf", enabled: false)])
    data = SiteSocialLinks.compatibility(links)
    assert_equal "yangchengcheng4525", data["linkedin_username"]
    assert_equal "Lhccq34AAAAJ", data["scholar_userid"]
    refute data.key?("cv_pdf")
  end
end
