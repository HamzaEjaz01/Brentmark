# frozen_string_literal: true

class BulkUnassignLicenses
  include Sidekiq::Worker

  def perform
    user_product_versions =
      UserProductVersion
      .joins(:product_license, :user, :product)
      .active
      .expired_on(Time.zone.now.yesterday.to_date)
      .where(product_licenses: { owner_license: true })

    user_product_versions.each do |user_product_version|
      UnassignExpireLicense.new.perform(user_product_version)
    end
  end
end
