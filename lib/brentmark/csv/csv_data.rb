# frozen_string_literal: true

class CsvData
  attr_reader :header, :rows

  def initialize(header, rows)
    @header = header
    @rows = rows
  end
end
