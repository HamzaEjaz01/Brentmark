# frozen_string_literal: true

class PaymentService
  def initialize(payment: nil, controller: 'checkout', send_emails: true, true_user: nil)
    @payment = payment
    @controller = controller
    @send_emails = send_emails
    @true_user = true_user
  end

  def create_from_cart(cart_id:)
    cart =
      Cart.includes(user: :user_card, pending_line_items: { product: :product_versions }).find_by(id: cart_id)

    user, cart, line_items, user_card = validate_cart_for_payment(cart)

    begin
      @payment = initialize_payment_object(user, cart, user_card)
      cleanup_cart_after_payment(cart, user, line_items) if @payment.save!
    rescue Quickbooks::Payments::Error
      raise ExceptionHandler::ServiceError, 'Card Can Not Be Charged.'
    end
  end

  def renew_payment(user:, user_card:, line_item:)
    @payment = Payment.new(
      user_id: user.id, sub_total: line_item.product_renewal_price,
      total: line_item.product_renewal_price, cart_id: user.cart.id, card_last4: user_card.card_last4, status: 'automated'
    )

    if @payment.save!
      LineItemService.new.renew_line_item(line_item: line_item, payment: @payment)
      generate_qb_invoice_for_payment(user, by_reminder_worker: false, line_items: line_item)
    end

    @payment.reload
  end

  def bulk_renew_payment(user:, user_card:, line_items:)
    line_items_total = line_items.sum(&:product_renewal_price)

    @payment = Payment.new(
      user_id: user.id, sub_total: line_items_total,
      total: line_items_total, cart_id: user.cart.id, card_last4: user_card.card_last4, status: 'automated'
    )

    if @payment.save!
      LineItemService.new.bulk_renew_line_items(line_items: line_items, payment: @payment)
      generate_qb_invoice_for_payment(user, by_reminder_worker: false, line_items: line_items)
    end

    @payment.reload
  end

  def renew_manual_payment(user:, line_item:, generate_qb_invoice: true, by_reminder_worker: false)
    @payment = Payment.new(
      user_id: user.id, sub_total: line_item.product_renewal_price,
      total: line_item.product_renewal_price, cart_id: user.cart.id, status: 'manual'
    )

    if @payment.save!
      LineItemService.new.renew_line_item(line_item: line_item, payment: @payment)
      return send_renew_email_to_admin(@payment) unless generate_qb_invoice

      generate_qb_invoice_for_payment(user, by_reminder_worker: by_reminder_worker, line_items: line_item)
      update_quickbooks_invoice_link(@payment)
    end

    @payment
  end

  def bulk_renew_manual_payment(user:, line_items:, generate_qb_invoice: true, by_reminder_worker: false)
    line_items_total = line_items.sum(&:product_renewal_price)

    @payment = Payment.new(
      user_id: user.id, sub_total: line_items_total,
      total: line_items_total, cart_id: user.cart.id, status: 'manual'
    )

    if @payment.save!
      LineItemService.new.bulk_renew_line_items(line_items: line_items, payment: @payment)
      return send_renew_email_to_admin(@payment) unless generate_qb_invoice

      generate_qb_invoice_for_payment(user, by_reminder_worker: by_reminder_worker, line_items: line_items)
      update_quickbooks_invoice_link(@payment)
    end

    @payment
  end

  private

  def generate_qb_invoice_for_payment(user, by_reminder_worker:, line_items:)
    invoice = generate_invoice

    if user.credit_card? && !by_reminder_worker
      sales_tax = invoice.txn_tax_detail.total_tax
      amount, product = chargable_amuont_with_product(line_items)
      amount += sales_tax

      charge_response = charge_card(user.user_card, amount, user, product)
      create_quick_books_payment(invoice.id, @payment, user, sales_tax)
    end

    charge_response_id = charge_response.present? ? charge_response['id'] : nil
    @payment.update(external_invoice_id: invoice.id, order_number: invoice.doc_number,
                    external_charge_id: charge_response_id, sales_tax: sales_tax)

    SubscriptionMailer.manual_renew_notification(@payment).deliver_later unless by_reminder_worker
    mail_invoice
  end

  def create_charge(invoice_id, cart, user_card, sales_tax)
    return if cart.total_price.zero?
    if user_card.blank?
      raise ExceptionHandler::ServiceError, 'Subscription could not be renewed, Kindly check your credit card.'
    end

    charge_response = Quickbooks::Payments::Charge.new.create(
      body: Quickbooks::Payments::Presenters::CreateCharge.new.present(
        attrs: {
          amount: (cart.total_price + sales_tax).to_s,
          external_card_id: user_card.external_card_id
        }
      )
    )

    create_quick_books_payment(invoice_id, @payment, cart.user, sales_tax)
    charge_response
  end

  def generate_invoice
    invoice_service.create(user: @payment.user, payment: @payment, controller: @controller) if @payment
  end

  def mail_invoice(mail_to_client: true)
    return unless @payment

    invoice_service.email_invoice(payment: @payment, mail_to_client: @payment.send_email_invoice?)
  end

  def invoice_service
    @invoice_service = Quickbooks::Payments::Invoice.new
  end

  def initialize_payment_object(user, cart, user_card)
    payment = Payment.new(
      user_id: user.id, sub_total: cart.total_price(false), total: cart.total_price,
      coupon_code_id: cart.coupon_code_id, cart_id: cart.id, card_last4: user_card&.card_last4
    )
    payment.status = Payment.statuses[:manual] unless user.credit_card?

    payment
  end

  def cleanup_cart_after_payment(cart, user, line_items)
    cart_service(cart).associate_pending_line_items(@payment.id)
    invoice = generate_invoice
    sales_tax = invoice.txn_tax_detail.total_tax

    charge_response = user.credit_card? ? create_charge(invoice.id, cart, user.user_card, sales_tax) : nil

    cart_service(cart).mark_cart_as_paid(user_id: user.id)

    UserProductVersionService.new.insert_all(user: user, line_items: line_items, payment: @payment)

    external_charge_id = charge_response.present? ? charge_response['id'] : nil
    @payment.update(external_invoice_id: invoice.id, order_number: invoice.doc_number,
                    external_charge_id: external_charge_id, sales_tax: sales_tax)

    mail_invoice
    SubscriptionMailer.new_sale_notification(@payment).deliver_later

    update_quickbooks_invoice_link(@payment)

    @payment
  end

  def update_quickbooks_invoice_link(payment)
    qb_invoice = invoice_service.fetch_by_external_id(external_invoice_id: payment.external_invoice_id)
    payment.update(qb_invoice_link: qb_invoice.invoice_link)
  end

  def validate_cart_for_payment(cart)
    user = cart.user

    raise ExceptionHandler::ServiceError, 'User is required to complete checkout process.' unless user
    raise ExceptionHandler::ServiceError, 'QB customer needs to exist before charging card.' unless user.qb_id

    user_card = user.user_card
    if user.credit_card? && !user_card
      raise ExceptionHandler::ServiceError, 'Card is required to create a payment.'
    end

    line_items = cart.pending_line_items
    return [user, cart, line_items, user_card] if line_items.present?

    raise ExceptionHandler::CheckoutError, 'No pending Line Items present in cart to be charged for this payment.'
  end

  def create_quick_books_payment(invoice_id, payment, user, sales_tax = 0)
    return true if payment.sub_total.zero?

    amount = payment.total + sales_tax

    line = Quickbooks::Model::Line.new
    line.amount = amount
    line.linked_transactions << Quickbooks::Model::LinkedTransaction.new(txn_id: invoice_id, txn_type: 'Invoice')

    qb_payment = Quickbooks::Model::Payment.new(customer_id: user.qb_id, total: amount)
    qb_payment.line_items << line

    qb_payment_service.create(qb_payment)
  end

  def qb_payment_service
    @qb_payment_service ||= Quickbooks::Service::Payment.new(
      access_token: Quickbooks::Payments::Authenticator.new.quickbooks_access_token,
      company_id: QUICKBOOKS_REALM_ID
    )
  end

  def send_renew_email_to_admin(payment)
    SubscriptionMailer.manual_renew_notification(payment).deliver_later
    payment
  end

  def cart_service(cart)
    @cart_service ||= CartService.new(cart: cart)
  end

  def create_renewal_charge(user_card, amount)
    if user_card.blank?
      raise ExceptionHandler::ServiceError, 'Subscription could not be renewed, kindly check your credit card.'
    end

    attrs = {
      amount: amount.to_s,
      external_card_id: user_card.external_card_id
    }
    body = Quickbooks::Payments::Presenters::CreateCharge.new.present(attrs: attrs)
    Quickbooks::Payments::Charge.new.create(body: body)
  end

  def charge_card(user_card, amount, user, product)
    create_renewal_charge(user_card, amount)
  rescue Quickbooks::Payments::Error
    SubscriptionMailer.renewal_error(user, product).deliver_later
    raise ExceptionHandler::ServiceError, 'Subscription could not be renewed, kindly check card.'
  end

  def chargable_amuont_with_product(line_items)
    if line_items.kind_of?(Array)
      [line_items.sum(&:product_renewal_price), line_items.first.product]
    else
      [line_items.product_renewal_price, line_items.product]
    end
  end
end
