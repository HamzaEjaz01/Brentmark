# frozen_string_literal: true

module Quickbooks
  module Payments
    class Invoice
      def create(user:, payment:, controller:)
        raise ExceptionHandler::ServiceError, 'There is no customer present.' unless user.qb_id
        raise ExceptionHandler::ServiceError, 'There are no line items.' if payment.line_items.blank?
        created_invoice = create_invoice_with_line_items(user, payment, controller)

        invoice = invoice_service.fetch_by_id(created_invoice.id)
        add_custom_fields(invoice, user)
      end

      def create_invoice_with_line_items(user, payment, controller)
        invoice = quickbooks_invoice_init(user, payment)
        invoice.line_items = payment.line_items.collect { |p_line_item| invoice_line_item(p_line_item, controller) }.flatten!

        invoice_service.create(invoice)

        rescue Quickbooks::IntuitRequestException => e
          raise ExceptionHandler::ServiceError, "PaymentId: #{payment.id}; #{e.message}"
      end

      def fetch_by_external_id(external_invoice_id:)
        invoice_service.fetch_by_id(external_invoice_id)
      rescue Quickbooks::IntuitRequestException
        raise ExceptionHandler::ServiceError, 'Could not process your request for now.'
      end

      def email_invoice(payment:, mail_to_client: true)
        return unless mail_to_client

        invoice = fetch_by_external_id(external_invoice_id: payment.external_invoice_id)
        invoice_service.send(invoice, CGI.escape(payment.user.email))
      end

      def download_invoice_pdf(invoice_id:)
        invoice = fetch_by_external_id(external_invoice_id: invoice_id)
        invoice_service.pdf(invoice)
      end

      def fetch_invoice_link(invoice_id:)
        invoice = fetch_by_external_id(external_invoice_id: invoice_id)
        invoice.invoice_link
      end

      private

      def invoice_service
        @invoice_service ||=
          Quickbooks::Service::Invoice.new(
            company_id: QUICKBOOKS_REALM_ID,
            access_token: Quickbooks::Payments::Authenticator.new.generate_new_token(QbCredential.first)
          )
      end

      def invoice_line_item(payment_line_item, controller)
        invoice_line_items = []
        total_amount = LineItemService.new.quantity_wise_price(true, controller: controller, line_item: payment_line_item)

        title = line_item_title(payment_line_item, controller)
        invoice_line_items <<
          invoice_single_line_item(title, total_amount, payment_line_item, controller)

        invoice_line_items
      end

      def invoice_single_line_item(title, total_amount, payment_line_item, controller)
        line_item = Quickbooks::Model::InvoiceLineItem.new
        line_item.amount = total_amount
        line_item.description = title
        line_item.sales_item! do |detail|
          detail.unit_price = total_amount / payment_line_item.quantity
          detail.quantity = payment_line_item.quantity

          item_service = Quickbooks::ItemService.new(payment_line_item.product)
          detail.item_id = if controller == 'renew'
                             item_service.renewal_item_id
                           else
                            item_service.sales_item_id
                           end
        end
        line_item
      end

      def quickbooks_invoice_init(user, payment)
        options = { customer_id: user.qb_id, txn_date: payment.created_at }

        if payment.automated?
          options.merge!(due_date: Date.current)
        else
          options.merge!(allow_online_credit_card_payment: true, allow_online_ach_payment: true)
        end

        Quickbooks::Model::Invoice.new(options)
      end

      def line_item_title(line_item, controller, title = '')
        title += LineItemService.new.line_item_discount_text(line_item)
        coupon = line_item.coupon_code
        return title += service_period(controller, line_item) if line_item.coupon_discount.zero? || coupon.blank?

        title += if coupon.percentage?
                   "(Coupon Discount #{coupon.discount_value}%)"
                 else
                   "(Coupon Discount #{coupon.discount_value} USD)"
                 end
        title += service_period(controller, line_item)
      end

      def add_custom_fields(invoice, user)
        invoice.custom_fields.first.string_value = user.customer_id

        invoice_service.update(invoice)
      end

      def service_period(controller, line_item)
        product = line_item.product
        return '' if product.publication? || product.media?

        if controller == 'checkout'
          purchased_at = line_item.created_at
          ["\n", purchased_at.strftime('%B %d, %Y'),' to ',
           (purchased_at + product.on_boarding_expiry.to_i.days).strftime('%B %d, %Y')].join
        else
          current_expiry = line_item.user_product_versions.last.expiry
          ["\n", current_expiry.strftime('%B %d, %Y'), ' to ',
           (current_expiry + product.renewal_expiry.to_i.days).strftime('%B %d, %Y')].join
        end
      end
    end
  end
end
