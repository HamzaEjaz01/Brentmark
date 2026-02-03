# frozen_string_literal: true

module AlertHelper
  def wordify_alert_status(alert)
    alert.to_be_published? ? 'Unpublish' : 'Publish'
  end
end
