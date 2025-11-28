# frozen_string_literal: true

require 'csv'

module Fit2csv
  class CSVExporter
    def self.export(positions, output_path = nil)
      csv_string = CSV.generate do |csv|
        csv << ['latitude', 'longitude', 'timestamp']
        positions.each do |pos|
          csv << [
            pos.latitude.round(6),
            pos.longitude.round(6),
            pos.timestamp.iso8601
          ]
        end
      end

      if output_path
        File.write(output_path, csv_string)
      else
        csv_string
      end
    end
  end
end