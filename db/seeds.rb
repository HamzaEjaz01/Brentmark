# frozen_string_literal: true

class Seeds
  class << self
    def call
      create_categories
      create_users
      create_products
    end

    def create_categories
      Category.create(
        [
          { name: 'Estate Planning' },
          { name: 'Financial Planning' },
          { name: 'Retirement Planning' }
        ]
      )
    end

    def create_users
      user_password = 'Creativefaze63#'
      admin_email = 'admin@brentmark.com'
      manager_email = 'manager@brentmark.com'

      admin_user = User.create!(
        email: admin_email,
        password: user_password,
        password_confirmation: user_password,
        role: 'admin',
        first_name: 'Admin',
        last_name: 'User',
        portal_policy: true,
        super_admin: true
      )
      manager_user = User.create!(
        email: manager_email,
        password: user_password,
        password_confirmation: user_password,
        role: 'manager',
        first_name: 'Manager',
        last_name: 'User',
        portal_policy: true
      )

      admin_onelogin_user = fetch_user(email: admin_email)
      manager_onelogin_user = fetch_user(email: manager_email)

      user_collection = [
        { user: admin_user, onelogin_response: admin_onelogin_user },
        { user: manager_user, onelogin_response: manager_onelogin_user }
      ]

      user_collection.each do |user_data|
        response = user_data[:onelogin_response]
        user = user_data[:user]

        if response.data.count.positive?
          user.update_attribute('onelogin_id', response.data.first.id)
        else
          add_user_on_onelogin(user, user_password)
        end
      end
    end

    def create_products
      first_category = Category.first
      second_category = Category.second
      third_category = Category.third
      Product.create!(
        [
          { title: 'Estate Planning Tools', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: first_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Estate Planning QuickView', renewal_price: 130, sales_price: 110, discount_price: 65, product_type: 'web_app', status: 'publish', category: first_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'PFP Notebook', renewal_price: 140, sales_price: 90, discount_price: 70, product_type: 'web_app', status: 'publish', category: first_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Charitable Financial Planner', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: second_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Savings Bond Toolkit', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: second_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Inherited IRAs: Tax Planning', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: second_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Retirement Distributions Planner', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: third_category, link: 'https://www.brentmark.com/shop/'},
          { title: 'Retirement Plan Analyzer', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: third_category, link: 'https://www.brentmark.com/shop/' },
          { title: 'Retirement Plan Analyzer 2', renewal_price: 120, sales_price: 100, discount_price: 60, product_type: 'web_app', status: 'publish', category: third_category, link: 'https://www.brentmark.com/shop/' },
        ]
      )
    end

    private

    def add_user_on_onelogin(user, password)
      response = Onelogin::SsoService.new.register_user(params: onelogin_create_params(user.attributes))
      user.update_attribute('onelogin_id', response.data.id)

      Onelogin::SsoService.new.assign_password(user_id: response.data.id, password: password)
    end

    def fetch_user(query_params)
      Onelogin::SsoService.new.find_user(params: query_params)
    end

    def onelogin_create_params(body)
      { firstname: body['first_name'], lastname: body['last_name'], email: body['email'] }
    end
  end
end

Seeds.call
