# frozen_string_literal: true

require "test_helper"

class TestParser < Minitest::Test
  FIXTURE_PATH = File.expand_path("fixtures/sample.fit", __dir__)

  def test_parses_fit_file
    positions = Fit2csv.parse(FIXTURE_PATH)

    assert_equal 496, positions.length
  end

  def test_extracts_coordinates
    positions = Fit2csv.parse(FIXTURE_PATH)
    first = positions.first

    assert_in_delta 38.110, first[:latitude], 0.001
    assert_in_delta(-122.865, first[:longitude], 0.001)
  end

  def test_extracts_timestamps
    positions = Fit2csv.parse(FIXTURE_PATH)
    first = positions.first

    assert_equal 2020, first[:timestamp].year
    assert_equal 7, first[:timestamp].month
    assert_equal 19, first[:timestamp].day
  end

  def test_convert_returns_csv_string
    csv = Fit2csv.convert(FIXTURE_PATH)

    assert csv.start_with?("latitude,longitude,timestamp")
    assert_equal 497, csv.lines.count  # header + 496 positions
  end
end
