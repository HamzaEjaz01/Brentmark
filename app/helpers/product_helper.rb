# frozen_string_literal: true

module ProductHelper
  def product_version_attachments(product_version)
    return product_version.product_version_attachments.build if product_version.new_record?

    product_version.product_version_attachments
  end

  def product_attachment(product)
    return product.build_product_attachment if product.product_attachment.blank?

    product.product_attachment
  end

  def category_filter_classes(category_slug, category_id)
    classes = category_slug.presence || 'all'
    classes += ' active' if params[:category_id].to_i == category_id || params[:product_type].to_s == category_id

    classes
  end

  def attachment_uploader(uploader)
    uploader.new
  end

  def fetch_max_image_size(uploader)
    attachment_uploader(uploader).size_range.last
  end

  def whitelist_image_types(uploader)
    attachment_uploader(uploader).content_type_whitelist
  end

  def fetch_allowed_extensions(uploader)
    whitelist_image_types(uploader).map(&:upcase).join(', ')
  end

  def fetch_accepted_mimetypes(uploader, prepend_by = nil)
    whitelist_image_types(uploader).map do |mime_type|
      prepend_by ? "#{prepend_by}/#{mime_type}" : mime_type
    end.join(',')
  end

  def fetch_image_label(image)
    image.present? ? image.file.filename : '&nbsp;'.html_safe
  end

  def fetch_category_icon_name(category)
    category.name.parameterize.underscore
  end

  def fetch_image_thumb(product)
    product.image_url.present? ? product.image_url(version: :thumb) : ''
  end

  def product_name_with_type(product)
    "#{product.title} (#{product.product_type.titleize})"
  end

  def display_licenses(subscriptions)
    content_tag :ul do
      subscriptions.each do |subscription|
        concat(content_tag(:li, subscription.license))
      end
    end
  end

  def show_product?(product)
    (product.customized? && true_user.blank?) ||
      (product.customized? && (true_user.client? || true_user.manager?))
  end

  def show_product_price(product)
    return round_off_price(product.renewal_price) unless product.desktop_app? || product.web_app? || product.membership?

    round_off_price(product.on_boarding_price)
  end

  def show_add_to_cart?(product_id)
    return if product_id.blank?

    product = Product.find(product_id)
    return [true, false, product.membership?] unless product.publication? || product.media?

    [!current_cart_product_ids.include?(product_id.to_i), true, false]
  end

  def alert_product_names(alert)
    return if alert.general?

    product_titles = Product.for_user_alert(current_user.id, alert.product_ids)
    "Product(s): For #{product_titles.split(',').join(', ')}"
  end

  def display_product_type(type)
    case type
    when 'desktop_app'
      'DESKTOP PRODUCT'
    when 'web_app'
      'WEB PRODUCT'
    when 'publication'
      'PUBLICATION'
    when 'membership'
      'MEMBERSHIP'
    end
  end
end
