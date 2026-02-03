# frozen_string_literal: true

module Quickbooks
  class CustomerService
    def create(user:)
      raise ExceptionHandler::ServiceError, 'Could not create customer without username.' unless user.username

      customer = Quickbooks::Model::Customer.new
      customer = customer_info(customer, user)
      customer.billing_address = customer.shipping_address = billing_address(user)

      begin
        same_qb_user = quickbooks_customer_service.find_by(:display_name, user.username).first
        if same_qb_user.present?
          user if user.reload.update_attribute('qb_id', same_qb_user.id)
        else
          quickbooks_customer = quickbooks_customer_service.create(customer)
          user if user.reload.update_attribute('qb_id', quickbooks_customer.id)
        end
      rescue StandardError => e
        e.message
      end
    end

    def fetch(user:)
      return unless user&.qb_id

      begin
        quickbooks_customer_service.fetch_by_id(user.qb_id)
      rescue StandardError
        return
      end
    end

    def update(user:)
      raise ExceptionHandler::ServiceError, 'Could not update customer without id.' unless user.qb_id

      customer = quickbooks_customer_service.fetch_by_id(user.qb_id)
      customer = customer_info(customer, user)
      customer.billing_address = customer.shipping_address = billing_address(user)

      begin
        quickbooks_customer_service.update(customer)
      rescue StandardError => e
        e.message
      end
    end

    def active?(user:)
      customer = fetch(user: user)

      customer&.active?
    end

    private

    def quickbooks_customer_service
      @quickbooks_customer_service ||=
        Quickbooks::Service::Customer.new(
          access_token: Quickbooks::Payments::Authenticator.new.quickbooks_access_token,
          company_id: QUICKBOOKS_REALM_ID
        )
    end

    def customer_info(customer, user)
      customer.company_name = user.company_name
      customer.primary_phone = Quickbooks::Model::TelephoneNumber.new(user.phone)
      customer.given_name = user.first_name
      customer.family_name = user.last_name
      customer.display_name = user.username
      customer.email_address = user.reload.email

      customer
    end

    def billing_address(user)
      billing_info = user.billing_info

      city = billing_info&.city&.presence || user.city
      state = billing_info&.state&.presence || user.state
      country = billing_info&.country&.presence || user.country

      Quickbooks::Model::PhysicalAddress.new(
        line1: billing_info&.address&.presence || user.address_line1,
        city: city,
        country_sub_division_code: state,
        country: country,
        postal_code: billing_info&.zip_code&.presence || user.zip_code
      )
    end
  end
end
