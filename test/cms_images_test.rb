# frozen_string_literal: true

require "minitest/autorun"
require "liquid"
require "tmpdir"
require_relative "../_plugins/cms_images"

class CmsImagesTest < Minitest::Test
  FIGURE = <<~HTML.freeze
    <figure><picture>
      <source srcset="/assets/img/photo-480.webp 480w, /assets/img/photo-800.webp 800w," type="image/webp">
      <img src="/assets/img/photo.jpg?v=old" class="img-fluid rounded-circle" alt="Profile">
    </picture></figure>
  HTML

  def test_same_name_replacement_updates_the_original_and_every_responsive_source
    Dir.mktmpdir do |directory|
      file = File.join(directory, "photo.jpg")
      File.write(file, "first upload")
      first = CmsImages.version(directory, "/photo.jpg")
      File.write(file, "replacement upload")
      replacement = CmsImages.version(directory, "/photo.jpg")
      refute_equal first, replacement

      document = Nokogiri::HTML5.fragment(CmsImages.render(FIGURE, replacement))
      assert_equal "/assets/img/photo.jpg?v=#{replacement}", document.at_css("img")["src"]
      candidates = document.at_css("source")["srcset"].split(", ")
      assert_equal ["/assets/img/photo-480.webp?v=#{replacement} 480w", "/assets/img/photo-800.webp?v=#{replacement} 800w"], candidates
    end
  end

  def test_circular_portraits_use_a_square_crop
    document = Nokogiri::HTML5.fragment(CmsImages.render(FIGURE, "version"))
    style = document.at_css("img")["style"]
    assert_includes style, "aspect-ratio: 1 / 1"
    assert_includes style, "object-fit: cover"
    assert_equal "Profile", document.at_css("img")["alt"]
  end

  def test_the_site_figure_template_applies_the_filter_with_liquid_context
    Dir.mktmpdir do |directory|
      File.write(File.join(directory, "photo.jpg"), "uploaded photo")
      context = {
        "site" => { "imagemagick" => { "enabled" => true, "widths" => [480, 800] } },
        "include" => { "path" => "photo.jpg", "class" => "rounded-circle", "alt" => "Profile" }
      }
      template = Liquid::Template.parse(File.read(File.expand_path("../_includes/figure.liquid", __dir__)))
      html = template.render!(context, registers: { site: Struct.new(:source).new(directory) })
      document = Nokogiri::HTML5.fragment(html)
      assert_includes document.at_css("source")["srcset"], ".webp?v="
      assert_includes document.at_css("img")["style"], "object-fit: cover"
    end
  end

  def test_turning_the_circular_setting_off_preserves_the_photos_proportions
    document = Nokogiri::HTML5.fragment(CmsImages.render(FIGURE.sub("rounded-circle", "rounded"), "version"))
    refute_includes document.at_css("img")["style"].to_s, "aspect-ratio"
  end

  def test_existing_query_parameters_and_fragments_are_preserved
    assert_equal "/image.jpg?download=1&v=new#preview", CmsImages.version_url("/image.jpg?download=1&v=old#preview", "new")
  end

  def test_remote_urls_and_data_images_are_not_rewritten
    assert_equal "https://example.com/photo.jpg", CmsImages.version_url("https://example.com/photo.jpg", "new")
    html = '<img src="data:image/png;base64,AAAA" srcset="data:image/png;base64,AAAA">'
    document = Nokogiri::HTML5.fragment(CmsImages.render(html, nil))
    assert_equal "data:image/png;base64,AAAA", document.at_css("img")["srcset"]
  end

  def test_legacy_paths_with_or_without_a_leading_slash_share_the_same_version
    Dir.mktmpdir do |directory|
      File.write(File.join(directory, "photo.jpg"), "image")
      assert_equal CmsImages.version(directory, "photo.jpg"), CmsImages.version(directory, "/photo.jpg")
      assert_nil CmsImages.version(directory, "https://example.com/photo.jpg")
      assert_nil CmsImages.version(directory, "../missing.jpg")
    end
  end
end
