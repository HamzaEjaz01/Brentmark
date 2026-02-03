# frozen_string_literal: true

class Searchable < ApplicationService
  attr_reader :klass_relation, :search_term, :filter, :comparison_filter, :array_filters, :associated_models,
              :sort

  def initialize(klass_relation:, search_term: nil, filter: {}, options: {}, sort: {})
    @klass_relation = klass_relation
    @search_term ||= search_term
    @filter ||= filter
    @sort ||= sort
    @comparison_filter ||= options.dig(:comparison_filter)
    @array_filters ||= options.dig(:array_filters)
    @associated_models = klass_relation.associated_models_search.presence
  end

  def call
    result = build_relation
    if search_term.present? || filter.present?
      ids = perform_search(result)
      result = build_relation.where(id: ids.flatten)
    end
    result.latest(sort)
  end

  private

  def build_relation
    return klass_relation if associated_models.blank?

    klass_relation.joins(associated_models)
  end

  def perform_search(data)
    ids = []
    data.in_batches(of: 100) do |relation|
      relation = query_statement(relation) if search_term.present?
      relation = search_associated_models(relation) if search_term.present? && associated_models.present?
      relation = apply_filters(relation) if filter.present?
      ids.push(relation.map(&:id))
    end

    ids
  end

  def search_associated_models(relation)
    associated_models.flat_map do |associated_model|
      fields = associated_model.to_s.classify.constantize.search_fields
      next unless fields

      relation.select do |item|
        item if fields.any? { |field| item.public_send(associated_model)[field].downcase.include?(search_term.downcase)}
      end
    end.compact
  end

  def apply_filters(relation)
    relation.select do |item|
      filter.all? do |key, value|
        values = Array(value).flat_map { |v| v.to_s.split(',').map(&:strip) }
        item_values = Array(item.send(key)).map(&:to_s)

        (item_values & values).any?
      end
    end
  end

  def query_statement(relation)
    fields = klass_relation.search_fields
    return relation unless fields

    relation.select do |item|
      item if fields.any? { |field| item[field]&.downcase&.include?(search_term.downcase)}
    end
  end
end
