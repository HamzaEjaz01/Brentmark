# frozen_string_literal: true

class ResponseService < ApplicationService
  attr_reader :data, :status

  def initialize(data:, status: :ok)
    @data = data
    @status = status
  end

  def valid?
    status == :ok
  end
end
