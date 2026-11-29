# frozen_string_literal: true

require "bibtex"
require "digest"
require "fileutils"

# Edit papers as CMS forms and keep al-folio's original bibliography renderer.
# Generated .bib files are build products; YAML is the source of truth.
module CmsBibliography
  TYPES = %w[article book booklet conference inbook incollection inproceedings manual mastersthesis misc phdthesis proceedings techreport unpublished].freeze
  CONTROLS = %w[citation_key entry_type draft].freeze
  PDF_FIELDS = %w[pdf supp poster slides].freeze

  def self.build(records, namespace)
    bibliography = BibTeX::Bibliography.new
    keys = []
    Array(records).each_with_index do |record, index|
      raise ArgumentError, "#{namespace}: entry #{index + 1} must be an object" unless record.is_a?(Hash)
      next if record["draft"] == true

      title = record["title"].to_s.strip
      raise ArgumentError, "#{namespace}: entry #{index + 1} needs a title" if title.empty?

      key = record["citation_key"].to_s.strip
      key = "#{namespace}-#{Digest::SHA256.hexdigest(title)[0, 12]}" if key.empty?
      raise ArgumentError, "#{namespace}: invalid citation key #{key.inspect}" unless key.match?(/\A[\w.:-]+\z/)
      raise ArgumentError, "#{namespace}: duplicate citation key #{key}" if keys.include?(key)

      keys << key
      type = record.fetch("entry_type", namespace == "wp" ? "unpublished" : "article").to_s
      raise ArgumentError, "#{namespace}: unsupported entry type #{type}" unless TYPES.include?(type)

      fields = record.each_with_object({}) do |(name, value), result|
        next if CONTROLS.include?(name) || value.nil? || value.to_s.strip.empty?
        raise ArgumentError, "#{namespace}: invalid field #{name.inspect}" unless name.match?(/\A[a-zA-Z][\w]*\z/)

        value = value.join(" and ") if name == "author" && value.is_a?(Array)
        value = value.to_s
        value = value.delete_prefix("/assets/pdf/").delete_prefix("assets/pdf/") if PDF_FIELDS.include?(name)
        value = value.delete_prefix("/assets/html/").delete_prefix("assets/html/") if name == "html" && !value.include?("://")
        value = value.delete_prefix("/assets/img/publication_preview/").delete_prefix("assets/img/publication_preview/") if name == "preview"
        value = value.sub(%r{\Ahttps?://(?:dx\.)?doi\.org/}, "") if name == "doi"
        result[name.to_sym] = value
      end
      bibliography.add(BibTeX::Entry.new(fields.merge(bibtex_type: type.to_sym, bibtex_key: key)))
    end
    bibliography.to_s
  end

  def self.write(site)
    directory = File.join(site.source, "_bibliography")
    FileUtils.mkdir_p(directory)
    { "publications" => ["cms_publications.bib", "pub"], "working_papers" => ["working_papers.bib", "wp"] }.each do |name, (filename, namespace)|
      File.write(File.join(directory, filename), build(site.data[name], namespace))
    end

    # al-folio expects a filename; the CMS stores a complete upload path.
    site.pages.each do |page|
      profiles = [page.data["profile"], *Array(page.data["profiles"])].compact
      profiles.each do |profile|
        next unless profile.is_a?(Hash) && profile["image"].is_a?(String)

        profile["image"] = profile["image"].delete_prefix("/assets/img/").delete_prefix("assets/img/")
      end
    end
  end
end

Jekyll::Hooks.register :site, :post_read do |site|
  CmsBibliography.write(site)
end
