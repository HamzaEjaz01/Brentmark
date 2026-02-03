namespace :renewal_invoices_fix do
  desc 'recreate renewal invoices with $0 bill'
  task recreate_invoices: :environment do
    payments = Payment.includes(:user_product_versions, user: :user_card).where(total: nil, soft_delete: false).where('Date(created_at) = ?', '2024-05-30')

    payments.find_each do |payment|
      user_product_versions = payment.user_product_versions
      SendManualInvoiceJob.perform_now(user_product_versions)
    end

    payments.update_all(soft_delete: true) # delete faulty payment objects
  end

  desc 'get users with $0 invoices'
  task get_user_info: :environment do
    payments = Payment.includes(:user).where(total: nil).where('Date(created_at) = ?', '2024-05-30')
    CSV.open("faulty-invoices-user-data.csv", 'w', write_headers: true, headers: ["Id", "Email", "Full Name", "Payment Method"]) do |csv|
      payments.find_each do |payment|
        user = payment.user
        csv << [user.id, user.full_name, user.email, user.payment_method]
      end
    end
  end
end
