# frozen_string_literal: true

require_relative "fit2csv/version"
require_relative "fit2csv/parser"
require_relative "fit2csv/csv_exporter"

module Fit2csv
  class Error < StandardError; end

  def self.convert(fit_file_path, csv_output_path = nil)
    positions = Parser.new(fit_file_path).parse
    CSVExporter.export(positions, csv_output_path)
  end

  def self.parse(fit_file_path)
    Parser.new(fit_file_path).parse
  end
end
