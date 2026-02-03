# frozen_string_literal: true

class UserProductVersionService
  def create(attrs:)
    user_product_version = UserProductVersion.new(attrs)

    return user_product_version.errors unless user_product_version.save!

    user_product_version
  end

  def insert_all(user:, line_items:, payment:)
    user_product_versions =
      line_items.collect { |line_item| line_item_data(user, line_item, payment) }
                .flatten!

    assign_license(user_product_versions)
  end

  def product_price_for_user(product:, user_id:)
    return product.discounted_price unless UserProductVersion.exists?(user_id: user_id, product_id: product['id'])

    product.price
  end

  def user_owns_product?(product_id:, user_id:)
    UserProductVersion.exists?(user_id: user_id, product_id: product_id)
  end

  def renew_subscription(user_product_version:, by_admin: false)
    if user_product_version.expiry > Time.current + 10.days && !by_admin
      raise ExceptionHandler::ServiceError, 'Subscription can be renewed only 10 days before expiry.'
    end

    user = user_product_version&.user
    user_card = user_product_version&.user&.user_card
    line_item = user_product_version.line_item
    product = user_product_version.product

    payment =
      PaymentService.new(controller: 'renew')
                    .renew_payment(user: user, user_card: user_card, line_item: line_item)

    renew_user_product_versions(user_product_version_ids: user_product_version.id,
                                payment_id: payment.id, status: 'paid',
                                current_expiry: user_product_version.expiry).first
  end

  def bulk_renew_subscriptions(user_product_versions:, by_admin: false)
    user_product_version = user_product_versions.first

    if user_product_version.expiry > Time.current + 10.days && !by_admin
      raise ExceptionHandler::ServiceError, 'Subscription can be renewed only 10 days before expiry.'
    end

    line_items = user_product_versions.map(&:line_item)
    user = user_product_version&.user
    user_card = user_product_version&.user&.user_card
    product = user_product_version.product

    payment =
      PaymentService.new(controller: 'renew')
                    .bulk_renew_payment(user: user,
                                        user_card: user_card, line_items: line_items)

    renew_user_product_versions(user_product_version_ids: user_product_versions.map(&:id), payment_id: payment.id,
                                status: 'paid', current_expiry: user_product_versions.first.expiry)
  end

  def renew_manual_subscription(user_product_version:, by_admin: false, generate_qb_invoice: true, by_reminder_worker: false)
    if user_product_version.expiry > Time.current + 10.days && (!by_admin && !by_reminder_worker)
      raise ExceptionHandler::ServiceError, 'Subscription can be renewed only 10 days before expiry.'
    end

    user = user_product_version&.user
    line_item = user_product_version.line_item

    payment = PaymentService.new(controller: 'renew')
                            .renew_manual_payment(
                              user: user,
                              line_item: line_item,
                              generate_qb_invoice: generate_qb_invoice,
                              by_reminder_worker: by_reminder_worker
                            )

    renew_user_product_versions(user_product_version_ids: user_product_version.id, payment_id: payment.id,
                                by_reminder_worker: by_reminder_worker, status: 'pending',
                                current_expiry: user_product_version.expiry).first
  end

  def bulk_renew_manual_subscriptions(user_product_versions:, by_admin: false, generate_qb_invoice: true, by_reminder_worker: false)
    user_product_version = user_product_versions.first

    if user_product_version.expiry > Time.current + 10.days && (!by_admin && !by_reminder_worker)
      raise ExceptionHandler::ServiceError, 'Subscription can be renewed only 10 days before expiry.'
    end

    line_items = user_product_versions.map(&:line_item)
    user = user_product_version&.user
    payment = PaymentService.new(controller: 'renew').bulk_renew_manual_payment(user: user, line_items: line_items,
                                                                                generate_qb_invoice: generate_qb_invoice,
                                                                                by_reminder_worker: by_reminder_worker)

    renew_user_product_versions(user_product_version_ids: user_product_versions.map(&:id), payment_id: payment.id,
                                by_reminder_worker: by_reminder_worker, status: 'pending',
                                current_expiry: user_product_versions.first.expiry)
  end

  def renew_user_product_versions(user_product_version_ids:, by_reminder_worker: false, status:, payment_id:, current_expiry:)
    user_product_versions = UserProductVersion.where(id: user_product_version_ids)

    attributes = { payment_id: payment_id, payment_status: status, renewal_reminder_notifier: true, thirty_days_incoice_sent: true }
    attributes = attributes.merge(renewal_reminder_notifier: false, new_purchase: false) if status == 'paid'

    if !by_reminder_worker && !user_product_versions.first.new_purchase?
      user_product_versions.each do |user_product_version|
        user_product_version.update(attributes
                                    .merge(expiry: current_expiry + user_product_version.product.renewal_expiry.to_i.days,
                                           prev_expiry: current_expiry))
      end
    else
      user_product_versions.update(attributes)
    end

    user_product_versions.reload
  end

  private

  def line_item_data(user, line_item, payment)
    product_versions = []

    (1..line_item.quantity).each do |_i|
      product_versions << build_product_version(line_item, user, payment,
                                                product_versions.pluck(:license).compact)
    end

    product_versions
  end

  def generate_license(line_item, product_licenses)
    license = line_item.product.acronym.to_s

    loop do
      license = "#{license}-#{LicenseGenerator.random_number}"
      break if !product_licenses.include?(license) && !UserProductVersion.exists?(license: license)
    end

    license
  end

  def current_time
    @current_time ||= Time.zone.now
  end

  def build_product_version(line_item, user, payment, product_licenses)
    expire_at = get_purchase_expiry(line_item)
    payment_status = payment_status(payment)
    product = line_item.product
    {
      product_id: line_item.product_id, user_id: user.id, license: generate_license(line_item, product_licenses),
      product_version_id: line_item.product_version_id, payment_id: payment.id, line_item_id: line_item.id,
      expiry: expire_at, created_at: current_time, updated_at: current_time, payment_status: payment_status,
      autorenew: product.membership?, new_purchase: new_purchase_flag(payment_status)
    }
  end

  def new_purchase_flag(payment_status)
    payment_status != UserProductVersion.payment_statuses[:paid]
  end

  def payment_status(payment)
    return UserProductVersion.payment_statuses[:pending] if payment.manual?

    UserProductVersion.payment_statuses[:paid]
  end

  def get_purchase_expiry(line_item)
    product = line_item.product
    return if product.publication? || product.media?

    Time.zone.now + product.on_boarding_expiry.to_i.days
  end

  def assign_license(user_product_versions)
    purchased_product_ids = user_product_versions.pluck(:product_id)
    product_ids = Product.not_publication.not_media.where(id: purchased_product_ids).pluck(:id)

    UserProductVersion.insert_all(user_product_versions)
    user_id = user_product_versions.first[:user_id]

    product_ids.each do |product_id|
      prodcut_license = ProductLicense.find_by(user_id: user_id, product_id: product_id)
      next if prodcut_license.present?

      new_purchased_qty = user_product_versions
                          .select { |user_product_version| user_product_version[:product_id] == product_id }.count
      user_product_version = UserProductVersion.where(product_id: product_id, user_id: user_id)
                                               .last(new_purchased_qty).first

      LicenseManagmentService.new(user_product_version: user_product_version).create_product_owner_license
    end
  end
end
