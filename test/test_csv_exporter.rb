# frozen_string_literal: true

require "test_helper"

class TestCSVExporter < Minitest::Test
  Position = Fit2csv::Parser::Position

  def test_export_to_string
    positions = [
      Position.new(DateTime.new(2024, 1, 1, 10, 30, 0), 37.7749, -122.4194),
      Position.new(DateTime.new(2024, 1, 1, 10, 31, 0), 37.7849, -122.4094)
    ]

    csv_string = Fit2csv::CSVExporter.export(positions)

    lines = csv_string.split("\n")
    assert_equal "latitude,longitude,timestamp", lines[0]
    assert_match(/37\.7749,-122\.4194,2024-01-01T10:30:00/, lines[1])
    assert_match(/37\.7849,-122\.4094,2024-01-01T10:31:00/, lines[2])
  end

  def test_export_to_file
    positions = [
      Position.new(DateTime.new(2024, 1, 1, 10, 30, 0), 37.7749, -122.4194)
    ]

    Tempfile.create(['output', '.csv']) do |file|
      Fit2csv::CSVExporter.export(positions, file.path)

      content = File.read(file.path)
      assert_match(/latitude,longitude,timestamp/, content)
      assert_match(/37\.7749,-122\.4194,2024-01-01T10:30:00/, content)
    end
  end

  def test_export_empty_positions
    csv_string = Fit2csv::CSVExporter.export([])

    assert_equal "latitude,longitude,timestamp\n", csv_string
  end

  def test_precision_rounding
    positions = [
      Position.new(DateTime.new(2024, 1, 1, 10, 30, 0), 37.774912345678, -122.419423456789)
    ]

    csv_string = Fit2csv::CSVExporter.export(positions)

    assert_match(/37\.774912,-122\.419423/, csv_string)
  end
end
