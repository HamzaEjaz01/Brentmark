# frozen_string_literal: true

desc 'Send Welcome emails'

task create_user_qb_account: :environment do
  User.where(imported: true).find_each do |user|
    customer_service = Quickbooks::CustomerService.new

    if user.qb_id.present?
      customer_service.update(user: user)
    else
      customer_service.create(user: user)
    end
  end
end
