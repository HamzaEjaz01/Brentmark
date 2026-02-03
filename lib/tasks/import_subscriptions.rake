# frozen_string_literal: true

desc 'Import users with subscriptions'

require 'csv'

task import_subscriptions: :environment do

  ActiveRecord::Base.transaction do
    file_path = [Rails.root, '/public/user_subscriptions.csv'].join

    CSV.foreach(file_path, headers: true).with_index do |row, index|
      acronym = row['ACRONYMS']
      title = row['PRODUCT NAME']

      if row['PRODUCT NAME'].nil?
        puts "Skipped #{acronym} due to missing product name"
        next
      end

      puts "Process row #{index + 1} : #{title} #{acronym}"
      puts "#{row.inspect}"

      product = Product.find_by(title: title) || Product.find_by(acronym: acronym)
      product_version = product.fetch_latest_version&.id

      user = find_or_create_user(row, index)
      add_user_product_versions(user, row, product, product_version)
    end
  end
end

def us_states
  @us_states ||= {
    'AK' => 'Alaska',
    'AL' => 'Alabama',
    'AR' => 'Arkansas',
    'AZ' => 'Arizona',
    'CA' => 'California',
    'CO' => 'Colorado',
    'CT' => 'Connecticut',
    'DE' => 'Delaware',
    'FL' => 'Florida',
    'GA' => 'Georgia',
    'HI' => 'Hawaii',
    'IA' => 'Iowa',
    'ID' => 'Idaho',
    'IL' => 'Illinois',
    'IN' => 'Indiana',
    'KS' => 'Kansas',
    'KY' => 'Kentucky',
    'LA' => 'Louisiana',
    'MA' => 'Massachusetts',
    'MD' => 'Maryland',
    'ME' => 'Maine',
    'MI' => 'Michigan',
    'MN' => 'Minnesota',
    'MO' => 'Missouri',
    'MS' => 'Mississippi',
    'MT' => 'Montana',
    'NC' => 'North Carolina',
    'ND' => 'North Dakota',
    'NE' => 'Nebraska',
    'NH' => 'New Hampshire',
    'NJ' => 'New Jersey',
    'NM' => 'New Mexico',
    'NV' => 'Nevada',
    'NY' => 'New York',
    'OH' => 'Ohio',
    'OK' => 'Oklahoma',
    'OR' => 'Oregon',
    'PA' => 'Pennsylvania',
    'RI' => 'Rhode Island',
    'SC' => 'South Carolina',
    'SD' => 'South Dakota',
    'TN' => 'Tennessee',
    'TX' => 'Texas',
    'UT' => 'Utah',
    'VA' => 'Virginia',
    'VT' => 'Vermont',
    'WA' => 'Washington',
    'WI' => 'Wisconsin',
    'WV' => 'West Virginia',
    'WY' => 'Wyoming',
    # US Commonwealth and Territories
    "AS" => "American Samoa",
    "DC" => "District of Columbia",
    "FM" => "Federated States of Micronesia",
    "GU" => "Guam",
    "MH" => "Marshall Islands",
    "MP" => "Northern Mariana Islands",
    "PW" => "Palau",
    "PR" => "Puerto Rico",
    "VI" => "Virgin Islands",
  }
end

def find_or_create_user(row, index)
  email = row['EMAILADDRE']

  unless Rails.env.production?
    a, b = email.split('@')
    encode_part = encode(a)
    email = [encode_part, b].join('@')
  end

  user = User.find_by(email: email)

  if user.blank?
    user = User.new(
      email: email,
      first_name: row["FIRST"],
      last_name: row['LAST'] || '-',
      role: "client",
      country: "United States (US)",
      payment_method: "cash",
      portal_policy: true,
      password: "#{SecureRandom.hex(User::PASSWORD_MIN_LENGTH / 2)}98y23123kjhHH#",
      imported: true
    )
    user.address_line1 = row['ADDRESS1'] if row['ADDRESS1'].present?
    user.address_line2 = row['ADDRESS2'] if row['ADDRESS2'].present?
    user.phone = row['PHONE'] if row['PHONE'].present?
    user.city = row['CITY'] if row['CITY'].present?
    user.state = us_states[row['STATE']] if row['STATE'].present?
    user.zip_code = row['ZIP'] if row['ZIP'].present?
    user.customer_id = fetch_customer_id
    user.full_name = [user.first_name, user.last_name].join(' ')
    user.username = fetch_username(user)
    user.skip_confirmation!
    user.save!
  end

  user.reload
end

def add_user_product_versions(user, row, product, product_version)
  cart = Cart.create(user_id: user.id)
  quantity = row['QUANTITY'] ? row['QUANTITY'] : 1

  line_item = LineItem.create(
    user_id: user.id,
    product_id: product.id,
    cart_id: cart.id,
    product_version_id: product_version,
    unit_price: product.renewal_price,
    quantity: quantity,
    on_boarding_price: product.on_boarding_price
  )

  PaymentService.new(controller: 'checkout', send_emails: false).create_from_cart(cart_id: cart.id)
  expiry = row['MAINTEXPIR'].to_s
  new_expiry = nil

  if expiry.present?
    slpit_date = expiry.split('/')
    new_expiry = Date.new((['20',slpit_date[2]].join).to_i, slpit_date[0].to_i, slpit_date[1].to_i)
  end

  line_item.user_product_versions.update_all(expiry: new_expiry, payment_status: 'paid')
end

def fetch_customer_id
  customer_id = ''

  loop do
    customer_id = SecureRandom.random_number(99_999_9)
    break unless User.exists?(customer_id: customer_id)
  end

  customer_id
end

def fetch_username(user)
  username = user.full_name

  loop do
    length = User.where(username: username).length
    username = length.to_i.positive? ? [username.split(' ').join('-'), length].join('-') : username

    break unless User.exists?(username: username)
  end

  username
end

ALPHABET = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
#generated with ALPHABET.split('').shuffle.join
ENCODING = "MOhqm0PnycUZeLdK8YvDCgNfb7FJtiHT52BrxoAkas9RWlXpEujSGI64VzQ31w"

def encode(text)
  text.tr(ALPHABET, ENCODING)
end

def decode(text)
  text.tr(ENCODING, ALPHABET)
end
