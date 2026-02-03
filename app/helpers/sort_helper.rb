# frozen_string_literal: true

module SortHelper
  def sortable(column, title = nil)
    title ||= column.titleize
    direction = column == sort_column && sort_direction == SORT_ASC ? SORT_DESC : SORT_ASC

    link_to sort: column, direction: direction, term: params[:term], filter: filters(params[:filter]) do
      concat(title)
      concat(content_tag(:span, content_tag(:i, '', class: 'fas fa-sort')))
    end
  end

  def filters(param_filters)
    filters = {}
    return filters if param_filters.blank?

    param_filters.each do |key, value|
      filters[key] = value
    end

    filters
  end
end
