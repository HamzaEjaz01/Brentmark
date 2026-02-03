# frozen_string_literal: true

module MediaHelper
  def render_applied_filters
    return unless params[:filter].present?

    filter_config = {
      product_ids: @media_associated_products.to_h,
      media_category_ids: @media_categories.to_h,
      access_type: Media.access_types.keys.index_with { |k| k.titleize }
    }

    safe_join(
      filter_config.flat_map do |key, values_map|
        selected_values = Array(params[:filter][key])
        
        selected_values.map do |val|
          next unless values_map[val.to_i] || values_map[val]

          link_to filtered_url_without(key, val), class: "applied-filter", remote: true do
            "#{values_map[val.to_i] || values_map[val]}".html_safe +
              content_tag(:span, "&times;".html_safe, class: "d-block ml-1")
          end
        end
      end.compact
    )
  end

  def filtered_url_without(filter_key, value)
    new_params = params.deep_dup
    filters = new_params[:filter] || {}

    filters[filter_key] = Array(filters[filter_key]) - [value.to_s]
    filters.delete(filter_key) if filters[filter_key].empty?

    new_params[:filter] = filters
    media_path(new_params.permit!)
  end
end
