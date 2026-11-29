# frozen_string_literal: true

require "minitest/autorun"
require "jekyll"
require_relative "../_plugins/cms_bibliography"

class CmsBibliographyTest < Minitest::Test
  def paper(**extra)
    { "title" => "Cities, work & mobility", "author" => "He, Junyao and Wang, Li", "year" => 2026 }.merge(extra.transform_keys(&:to_s))
  end

  def parse(records, namespace = "pub")
    BibTeX.parse(CmsBibliography.build(records, namespace))
  end

  def test_form_fields_round_trip_and_true_selected_flag
    entry = parse([paper(abstract: '中文 résumé: $x_{t}$', selected: true)]).entries.values.first
    assert_equal "Cities, work & mobility", entry[:title].to_s
    assert_equal '中文 résumé: $x_{t}$', entry[:abstract].to_s
    assert_equal "true", entry[:selected].to_s
    assert_equal "2026", entry[:year].to_s
  end

  def test_uploaded_paths_and_doi_are_normalized_for_the_original_theme
    entry = parse([paper(pdf: "/assets/pdf/paper.pdf", preview: "/assets/img/publication_preview/chart.png", doi: "https://doi.org/10.1234/example")]).entries.values.first
    assert_equal "paper.pdf", entry[:pdf].to_s
    assert_equal "chart.png", entry[:preview].to_s
    assert_equal "10.1234/example", entry[:doi].to_s
  end

  def test_external_pdf_is_preserved
    entry = parse([paper(pdf: "https://example.com/paper.pdf")]).entries.values.first
    assert_equal "https://example.com/paper.pdf", entry[:pdf].to_s
  end

  def test_working_papers_use_separate_keys_and_unpublished_type
    entry = parse([paper(note: "Under review")], "wp").entries.values.first
    assert_equal :unpublished, entry.type
    assert_match(/^wp-/, entry.key)
    assert_equal "Under review", entry[:note].to_s
  end

  def test_hidden_records_and_empty_lists_are_not_published
    assert_empty parse([paper(draft: true)]).entries
    assert_empty parse([]).entries
  end

  def test_duplicate_keys_cannot_silently_replace_papers
    assert_raises(ArgumentError) { parse([paper(citation_key: "same"), paper(title: "Another paper", citation_key: "same")]) }
  end

  def test_original_citation_keys_remain_available_to_template_posts
    entry = parse([paper(citation_key: "PhysRev.47.777")]).entries["PhysRev.47.777"]
    refute_nil entry
  end

  def test_missing_title_and_invalid_type_fail_the_build
    assert_raises(ArgumentError) { parse([paper(title: "")]) }
    assert_raises(ArgumentError) { parse([paper(entry_type: "invalid")]) }
  end
end
