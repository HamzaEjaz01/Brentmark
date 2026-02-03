# frozen_string_literal: true

class AlertService
  attr_accessor :user

  def initialize(user)
    @user = user
  end

  def acknowledge!
    AlertUser.acknowledge!(user, acknowledgeable_alerts)
  end

  def acknowledge_subscription(product)
    product_specific_alerts = Alert.for_products(user.id, product.alert_ids)
    AlertUser.acknowledge!(user, acknowledgeable_product_alerts(product_specific_alerts))
  end

  private

  def acknowledgeable_product_alerts(scope)
    alert_ids = []

    scope.each do |alert|
      alert_ids << alert.id if alert.acknowledgeable?(user)
    end

    alert_ids
  end

  def acknowledgeable_alerts
    product_specific_alerts = user.unacknowledged_alerts.where(general: false)

    acknowledgeable_alert_ids = acknowledgeable_product_alerts(product_specific_alerts)
    acknowledgeable_alert_ids += user.unacknowledged_alerts.where(general: true).ids

    acknowledgeable_alert_ids
  end
end
