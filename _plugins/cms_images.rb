# frozen_string_literal: true

require "digest"
require "nokogiri"
require "uri"

# Figure sources must share the original file's version: a browser usually loads
# a generated WebP from <source>, so versioning only <img src> is insufficient.
module CmsImages
  def self.local?(path)
    !path.to_s.match?(%r{\A(?:[a-z][a-z0-9+.-]*:|//)}i)
  end

  def self.version(source, image_path)
    return unless local?(image_path)

    path = image_path.to_s.split(/[?#]/, 2).first.to_s.delete_prefix("/")
    root = File.expand_path(source)
    file = File.expand_path(path, root)
    return unless file.start_with?("#{root}/") && File.file?(file)

    Digest::SHA256.file(file).hexdigest[0, 16]
  end

  def self.version_url(url, version)
    return url if version.nil? || url.to_s.empty? || !local?(url)

    base, fragment = url.split("#", 2)
    path, query = base.split("?", 2)
    params = URI.decode_www_form(query.to_s).reject { |key, _| key == "v" }
    params << ["v", version]
    result = "#{path}?#{URI.encode_www_form(params)}"
    fragment ? "#{result}##{fragment}" : result
  end

  def self.render(html, version)
    fragment = Nokogiri::HTML5.fragment(html)
    fragment.css("img").each do |image|
      image["src"] = version_url(image["src"], version) if image["src"]
      next unless image["class"].to_s.split.include?("rounded-circle")

      # A portrait with border-radius alone is an ellipse. Give circular photos
      # a square frame and crop the display while preserving the uploaded file.
      image["style"] = [image["style"], "aspect-ratio: 1 / 1; object-fit: cover; width: 100%; height: auto"].compact.join("; ")
    end
    fragment.css("source[srcset], img[srcset]").each do |image|
      next unless version

      image["srcset"] = image["srcset"].split(",").filter_map do |candidate|
        url, descriptor = candidate.strip.split(/\s+/, 2)
        next if url.to_s.empty?

        [version_url(url, version), descriptor].compact.join(" ")
      end.join(", ")
    end
    fragment.to_html
  end

  module Filters
    def cms_image_attributes(html, image_path)
      site = @context.registers[:site]
      CmsImages.render(html.to_s, CmsImages.version(site.source, image_path))
    end
  end
end

Liquid::Template.register_filter(CmsImages::Filters)
