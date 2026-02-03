# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  PER_PAGE = 100
  self.abstract_class = true

  scope :latest, ->(column: :created_at, sort: :desc) { order(column => sort) }

  def self.associated_models_search; end

  def self.search_fields; end

  def self.current_time
    Time.zone.now
  end
end
