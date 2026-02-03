# frozen_string_literal: true

class ProductService
  PER_PAGE = Product::PER_PAGE_ON_SHOP

  def fetch_products(params, true_user = nil, current_user = nil)
    products =
      if params[:product_type].to_s == "media"
        fetch_media_products
      else
        non_media_products = fetch_non_media_products(params, true_user, current_user)

        # Only add fake/media products if category_id is not given
        if params[:category_id].present?
          non_media_products
        else
          fake_products  = calculate_fake_products(non_media_products)
          media_products = fetch_media_products
          non_media_products + fake_products + media_products
        end
      end

    Kaminari.paginate_array(products, total_count: products.size)
            .page(params[:page])
            .per(PER_PAGE)
  end

  private

  def fetch_non_media_products(params, true_user, current_user)
    scope = Product.not_media
                   .with_category(params[:category_id])
                   .shop_products
                   .includes(:category)
                   .where(categories: { is_active: true })
                   .references(:category)

    if true_user.blank? || true_user.client? || true_user.manager?
      scope = scope.not_customized
    end

    if current_user.present?
      licensed_product_ids = current_user.product_licenses.non_owner_licenses.pluck(:product_id)
      scope = scope.where.not(id: licensed_product_ids)
    end

    scope.latest(column: :position, sort: :asc).to_a
  end

  def calculate_fake_products(products)
    remainder = products.size % PER_PAGE
    padding_needed = remainder.zero? ? 0 : PER_PAGE - remainder
    Array.new(padding_needed) { OpenStruct.new(is_fake: true) }
  end

  def fetch_media_products
    Product.media.active.publish
           .includes(:user_product_versions, media: [:media_categories, :products])
           .latest(column: :position, sort: :asc)
           .to_a
  end
end
