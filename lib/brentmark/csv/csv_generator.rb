# frozen_string_literal: true

class CsvGenerator
  attr_reader :csv_data

  def initialize(csv_data)
    @csv_data = csv_data
  end

  def csv
    CSV.generate(headers: true) do |csv|
      csv << csv_data.header
      csv_data.rows.each do |row|
        csv << row
      end
    end
  rescue StandardError => e
    raise ExceptionHandler::CsvGeneratorError, e.message
  end
end
