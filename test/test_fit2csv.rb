# frozen_string_literal: true

require "test_helper"

class TestFit2csv < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::Fit2csv::VERSION
  end

  def test_module_responds_to_convert
    assert_respond_to Fit2csv, :convert
  end

  def test_module_responds_to_parse
    assert_respond_to Fit2csv, :parse
  end
end
