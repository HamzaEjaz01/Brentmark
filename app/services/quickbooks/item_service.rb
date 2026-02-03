# frozen_string_literal: true

module Quickbooks
  class ItemService
    attr_accessor :product

    def initialize(product)
      @product = product
    end

    def create_item(item_type)
      name = item_type == 'Renewal' ? product.acronym + ' - Renewal' : product.acronym + ' - Sales'
      parent_account = product.web_app? || product.desktop_app? ? 'Software' : 'Publication'
      parent = qb_item_service.find_by(:name, parent_account).first
      item = qb_item_service.find_by(:name, name).first

      if item.blank?
        item = Quickbooks::Model::Item.new(
          name: name,
          type: 'Service',
          sub_item: true,
          parent_id: parent.id,
          unit_price: product.price,
          taxable: true,
          income_account_id: Quickbooks::AccountService.new.income_account_id(product, item_type)
        )
        item = qb_item_service.create(item)
      end

      product.update_attribute(item_type == 'Renewal' ? :qb_renewal_item_id : :qb_sales_item_id, item.id)
      item
    end

    def update_item
      [product.qb_sales_item_id, product.qb_renewal_item_id].each do |qb_item_id|
        next if qb_item_id.blank?

        qb_item = qb_item_service.fetch_by_id(qb_item_id)

        qb_item.name = if product.qb_sales_item_id == qb_item_id
                         product.acronym + ' - Sales'
                       elsif product.qb_renewal_item_id == qb_item_id
                         product.acronym + ' - Renewal'
                       end

        qb_item.unit_price = product.price
        qb_item.sku = product.acronym
        qb_item.taxable = true
        qb_item_service.update(qb_item)
      end
    end

    def sales_item_id
      product.qb_sales_item_id.presence || create_item('Sales').id
    end

    def renewal_item_id
      product.qb_renewal_item_id.presence || create_item('Renewal').id
    end

    private

    def qb_item_service
      @qb_item_service ||= Quickbooks::Service::Item.new(
        access_token: Quickbooks::Payments::Authenticator.new.quickbooks_access_token,
        company_id: QUICKBOOKS_REALM_ID
      )
    end
  end
end
