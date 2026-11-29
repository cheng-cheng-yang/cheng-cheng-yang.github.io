# frozen_string_literal: true

require "uri"

# One editable list drives homepage icons, search links and citation metadata.
module SiteSocialLinks
  PLATFORMS = {
    "email" => ["Email", "fa-solid fa-envelope"],
    "orcid" => ["ORCID", "ai ai-orcid"],
    "linkedin" => ["LinkedIn", "fa-brands fa-linkedin"],
    "google_scholar" => ["Google Scholar", "ai ai-google-scholar"],
    "github" => ["GitHub", "fa-brands fa-github"],
    "researchgate" => ["ResearchGate", "ai ai-researchgate"],
    "x" => ["X", "fa-brands fa-x-twitter"],
    "bluesky" => ["Bluesky", "fa-brands fa-bluesky"],
    "website" => ["Website", "fa-solid fa-globe"],
    "cv" => ["CV", "ai ai-cv"]
  }.freeze

  def self.visible(records)
    Array(records).filter_map do |record|
      next unless record.is_a?(Hash) && record["enabled"] != false

      platform = record["platform"].to_s
      defaults = PLATFORMS[platform]
      next unless defaults

      url = record["url"].to_s.strip
      next if url.empty?

      url = "mailto:#{url}" if platform == "email" && !url.include?(":")
      begin
        uri = URI.parse(url)
      rescue URI::InvalidURIError
        next
      end
      local = url.start_with?("/") && !url.start_with?("//")
      web = %w[https http].include?(uri.scheme) && !uri.host.to_s.empty?
      email = platform == "email" && uri.scheme == "mailto"
      next unless local || web || email

      label = record["label"].to_s.strip
      { "platform" => platform, "label" => label.empty? ? defaults[0] : label, "url" => url, "icon" => defaults[1] }
    end
  end

  def self.compatibility(links)
    links.each_with_index.each_with_object({}) do |(link, index), result|
      uri = URI.parse(link["url"])
      key, value = case link["platform"]
                   when "email"
                     ["email", uri.opaque] if uri.scheme == "mailto"
                   when "orcid"
                     ["orcid_id", uri.path.delete_prefix("/")] if uri.host == "orcid.org"
                   when "linkedin"
                     ["linkedin_username", uri.path.delete_prefix("/in/").delete_suffix("/")] if %w[linkedin.com www.linkedin.com].include?(uri.host) && uri.path.start_with?("/in/")
                   when "google_scholar"
                     ["scholar_userid", URI.decode_www_form(uri.query.to_s).to_h["user"]] if uri.host == "scholar.google.com"
                   when "github"
                     ["github_username", uri.path.delete_prefix("/").delete_suffix("/")] if uri.host == "github.com"
                   end
      if key && value && !result.key?(key)
        result[key] = value
      else
        result["#{PLATFORMS.fetch(link['platform'])[0]} #{index + 1}"] = { "title" => link["label"], "url" => link["url"], "logo" => link["icon"] }
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  next unless site.data["social_links"].is_a?(Array)

  links = SiteSocialLinks.visible(site.data["social_links"])
  site.data["visible_social_links"] = links
  site.data["socials"] = SiteSocialLinks.compatibility(links)
end
