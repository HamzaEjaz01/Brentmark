# frozen_string_literal: true

class AlertUser < ApplicationRecord
  STATUSES = {
    un_acknowledged: 'un_acknowledged',
    acknowledged: 'acknowledged'
  }.freeze

  belongs_to :alert
  belongs_to :user

  enum status: STATUSES

  def self.acknowledge!(user, alert_ids)
    where(user_id: user.id, alert_id: alert_ids).update_all(status: STATUSES[:acknowledged])
  end
end
