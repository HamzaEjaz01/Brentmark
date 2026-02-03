# frozen_string_literal: true

module Quickbooks
  class AccountService
    def income_account_id(product, item_type)
      if item_type == 'Sales'
        product.qb_sales_account_id.presence || create_income_account(product, item_type).id
      else
        product.qb_renewal_account_id.presence || create_income_account(product, item_type).id
      end
    end

    private

    def create_income_account(product, item_type)
      name = item_type == 'Renewal' ? product.acronym + ' - Renewal' : product.acronym + ' - Sales'
      parent_account = product.web_app? || product.desktop_app? ? 'Software' : 'Publication'
      parent = qb_account_service.find_by(:fully_qualified_name, parent_account).first
      account = qb_account_service.find_by(:name, name).first

      if account.blank?
        account = Quickbooks::Model::Account.new(
          name: name,
          classification: 'Revenue',
          account_type: 'Income',
          account_sub_type: 'SalesOfProductIncome',
          parent_id: parent.id
        )

        account = qb_account_service.create(account)
      end

      product.update_attribute(item_type == 'Renewal' ? :qb_renewal_account_id : :qb_sales_account_id, account.id)
      account
    end

    def qb_account_service
      @qb_account_service ||= Quickbooks::Service::Account.new(
        access_token: Quickbooks::Payments::Authenticator.new.quickbooks_access_token,
        company_id: QUICKBOOKS_REALM_ID
      )
    end
  end
end
