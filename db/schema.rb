# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `rails
# db:schema:load`. When creating a new database, `rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2025_06_03_084116) do

  create_table "action_text_rich_texts", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "name", null: false
    t.text "body", size: :long
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.bigint "byte_size", null: false
    t.string "checksum", null: false
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "activities", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id"
    t.string "loggable_type"
    t.bigint "loggable_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "ip_address_ciphertext"
    t.string "ip_address_bidx"
    t.text "user_agent"
    t.integer "clicks_count", default: 0
    t.index ["loggable_type", "loggable_id"], name: "index_activities_on_loggable_type_and_loggable_id"
    t.index ["user_id"], name: "index_activities_on_user_id"
  end

  create_table "alert_users", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "alert_id"
    t.bigint "user_id"
    t.string "status", default: "un_acknowledged", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["alert_id"], name: "index_alert_users_on_alert_id"
    t.index ["user_id"], name: "index_alert_users_on_user_id"
  end

  create_table "alerts", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "status", default: "active", null: false
    t.datetime "publish_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "title"
    t.text "message", size: :long
    t.boolean "general", default: true
  end

  create_table "billing_infos", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "user_card_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "address_ciphertext"
    t.text "city_ciphertext"
    t.text "state_ciphertext"
    t.text "zip_code_ciphertext"
    t.text "country_ciphertext"
    t.string "address_bidx"
    t.string "city_bidx"
    t.string "state_bidx"
    t.string "zip_code_bidx"
    t.string "country_bidx"
    t.index ["user_card_id"], name: "index_billing_infos_on_user_card_id"
    t.index ["user_id"], name: "index_billing_infos_on_user_id"
  end

  create_table "bulletins", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "user_notifiable_type"
    t.bigint "user_notifiable_id"
    t.bigint "user_id"
    t.string "status", default: "un_acknowledged", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "recently_added", default: true
    t.index ["user_id"], name: "index_bulletins_on_user_id"
    t.index ["user_notifiable_type", "user_notifiable_id"], name: "index_bulletins_on_user_notifiable_type_and_user_notifiable_id"
  end

  create_table "carts", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "coupon_code_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["coupon_code_id"], name: "index_carts_on_coupon_code_id"
    t.index ["user_id"], name: "index_carts_on_user_id"
  end

  create_table "categories", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "slug"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "name"
    t.boolean "is_active", default: true, null: false
    t.index ["name"], name: "index_categories_on_name", unique: true
    t.index ["slug"], name: "index_categories_on_slug", unique: true
  end

  create_table "content_types", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "title"
    t.text "content", size: :long
    t.integer "position"
    t.index ["product_id"], name: "index_content_types_on_product_id"
  end

  create_table "coupon_code_products", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "coupon_code_id"
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["coupon_code_id"], name: "index_coupon_code_products_on_coupon_code_id"
    t.index ["product_id"], name: "index_coupon_code_products_on_product_id"
  end

  create_table "coupon_codes", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.integer "discount_type", null: false
    t.datetime "expiry"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.datetime "active_from"
    t.text "code_ciphertext"
    t.string "code_bidx"
    t.integer "discount_value", default: 0, null: false
    t.integer "redeem_times", default: 1, null: false
  end

  create_table "feature_flags", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.boolean "captcha", default: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
  end

  create_table "friendly_id_slugs", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true, length: { slug: 70, scope: 70 }
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type", length: { slug: 140 }
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "line_items", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.integer "status", default: 0
    t.bigint "user_id"
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "cart_id", null: false
    t.bigint "payment_id"
    t.bigint "product_version_id"
    t.bigint "coupon_code_id"
    t.integer "quantity", default: 0, null: false
    t.integer "coupon_discount", default: 0
    t.float "unit_price"
    t.float "on_boarding_price"
    t.index ["cart_id"], name: "index_line_items_on_cart_id"
    t.index ["coupon_code_id"], name: "index_line_items_on_coupon_code_id"
    t.index ["payment_id"], name: "index_line_items_on_payment_id"
    t.index ["product_id"], name: "index_line_items_on_product_id"
    t.index ["product_version_id"], name: "index_line_items_on_product_version_id"
    t.index ["user_id"], name: "index_line_items_on_user_id"
  end

  create_table "media", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.integer "media_type", default: 0, null: false
    t.integer "access_type", default: 0, null: false
    t.string "file"
    t.string "file_2"
    t.string "vimeo_file_id"
    t.string "vimeo_file_2_id"
    t.boolean "bundled", default: false
    t.bigint "product_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["product_id"], name: "index_media_on_product_id"
  end

  create_table "media_categories", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "slug"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "name"
    t.boolean "is_active", default: true, null: false
    t.index ["name"], name: "index_media_categories_on_name", unique: true
    t.index ["slug"], name: "index_media_categories_on_slug", unique: true
  end

  create_table "media_media_categories", id: false, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "media_id", null: false
    t.bigint "media_category_id", null: false
    t.index ["media_category_id", "media_id"], name: "index_media_media_categories_on_media_category_id_and_media_id", unique: true
    t.index ["media_id", "media_category_id"], name: "index_media_media_categories_on_media_id_and_media_category_id", unique: true
  end

  create_table "media_products", id: false, options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "media_id", null: false
    t.bigint "product_id", null: false
    t.index ["media_id", "product_id"], name: "index_media_products_on_media_id_and_product_id", unique: true
    t.index ["product_id", "media_id"], name: "index_media_products_on_product_id_and_media_id", unique: true
  end

  create_table "notes", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "creator_id"
    t.string "notable_type"
    t.bigint "notable_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "subject"
    t.text "content"
    t.index ["creator_id"], name: "index_notes_on_creator_id"
    t.index ["notable_type", "notable_id"], name: "index_notes_on_notable_type_and_notable_id"
  end

  create_table "notifiable_products", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "notifiable_type"
    t.bigint "notifiable_id"
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifiable_products_on_notifiable_type_and_notifiable_id"
    t.index ["product_id"], name: "index_notifiable_products_on_product_id"
  end

  create_table "notification_emails", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "email_address_ciphertext"
    t.string "email_address_bidx"
    t.index ["user_id"], name: "index_notification_emails_on_user_id"
  end

  create_table "notifications", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.boolean "send_email", default: false
    t.datetime "publish_at"
    t.string "slug"
    t.boolean "sent", default: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "signature_id"
    t.string "notification_type", null: false
    t.text "subject_ciphertext"
    t.text "message_ciphertext", size: :long
    t.string "subject_bidx"
    t.string "message_bidx"
    t.boolean "notify_all_users", default: false
    t.boolean "is_active", default: true
    t.index ["signature_id"], name: "index_notifications_on_signature_id"
  end

  create_table "payments", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "coupon_code_id"
    t.bigint "cart_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "status", default: 0
    t.text "external_invoice_id_ciphertext"
    t.text "external_charge_id_ciphertext"
    t.text "card_last4_ciphertext"
    t.text "qb_invoice_link_ciphertext"
    t.string "external_invoice_id_bidx"
    t.string "external_charge_id_bidx"
    t.string "card_last4_bidx"
    t.string "qb_invoice_link_bidx"
    t.string "order_number"
    t.float "sub_total"
    t.float "total"
    t.float "sales_tax", default: 0.0
    t.boolean "soft_delete", default: false
    t.index ["cart_id"], name: "index_payments_on_cart_id"
    t.index ["coupon_code_id"], name: "index_payments_on_coupon_code_id"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "product_attachments", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "attachment", null: false
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["product_id"], name: "index_product_attachments_on_product_id"
  end

  create_table "product_licenses", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "product_id"
    t.bigint "user_id"
    t.bigint "user_product_version_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.boolean "owner_license", default: false
    t.index ["user_id", "product_id"], name: "index_product_licenses_on_user_id_and_product_id", unique: true
    t.index ["user_product_version_id"], name: "index_product_licenses_on_user_product_version_id"
  end

  create_table "product_version_attachments", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "attachment", null: false
    t.bigint "product_version_id"
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["product_id"], name: "index_product_version_attachments_on_product_id"
    t.index ["product_version_id"], name: "index_product_version_attachments_on_product_version_id"
  end

  create_table "product_versions", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "product_id"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "slug"
    t.string "name"
    t.string "version"
    t.index ["product_id"], name: "index_product_versions_on_product_id"
  end

  create_table "products", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.datetime "sale_start_date"
    t.datetime "sale_end_date"
    t.integer "product_type", null: false
    t.integer "status", null: false
    t.string "image"
    t.string "slug"
    t.bigint "category_id"
    t.datetime "published_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.integer "position"
    t.string "title"
    t.string "acronym"
    t.float "renewal_price"
    t.float "sales_price"
    t.float "discount_price"
    t.float "on_boarding_price"
    t.float "one_month_price"
    t.string "link"
    t.string "qb_sales_item_id"
    t.text "short_description", size: :long
    t.integer "renewal_expiry"
    t.integer "on_boarding_expiry"
    t.integer "discount_price_quantity"
    t.boolean "is_active", default: true, null: false
    t.string "qb_sales_account_id", default: ""
    t.string "qb_renewal_account_id", default: ""
    t.string "qb_renewal_item_id", default: ""
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["slug"], name: "index_products_on_slug", unique: true
    t.index ["title"], name: "index_products_on_title", unique: true
  end

  create_table "qb_credentials", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "access_token_ciphertext"
    t.text "refresh_token_ciphertext"
    t.string "access_token_bidx"
    t.string "refresh_token_bidx"
  end

  create_table "signatures", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.integer "signature_type", default: 0, null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "body"
    t.text "footer"
    t.string "title"
  end

  create_table "user_cards", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.text "card_last4_ciphertext"
    t.text "card_exp_month_ciphertext"
    t.text "card_exp_year_ciphertext"
    t.text "card_type_ciphertext"
    t.text "external_card_id_ciphertext"
    t.string "card_last4_bidx"
    t.string "card_exp_month_bidx"
    t.string "card_exp_year_bidx"
    t.string "card_type_bidx"
    t.string "external_card_id_bidx"
    t.index ["external_card_id_bidx", "user_id"], name: "index_user_cards_on_external_card_id_bidx_and_user_id", unique: true
    t.index ["user_id"], name: "index_user_cards_on_user_id"
  end

  create_table "user_coupon_codes", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.bigint "user_id"
    t.bigint "coupon_code_id"
    t.integer "redeemed_times", default: 0, null: false
    t.index ["coupon_code_id"], name: "index_user_coupon_codes_on_coupon_code_id"
    t.index ["user_id"], name: "index_user_coupon_codes_on_user_id"
  end

  create_table "user_product_versions", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "product_id", null: false
    t.bigint "product_version_id"
    t.bigint "line_item_id", null: false
    t.bigint "payment_id", null: false
    t.boolean "autorenew", default: false, null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.datetime "expiry"
    t.boolean "subscription_ended_notifier", default: false
    t.integer "status", default: 0
    t.integer "payment_status", default: 0
    t.boolean "is_installed", default: false
    t.boolean "show_install_update", default: false
    t.datetime "downloaded_at"
    t.datetime "prev_expiry"
    t.boolean "renewal_reminder_notifier", default: false
    t.boolean "new_purchase", default: false
    t.boolean "thirty_days_incoice_sent", default: false
    t.text "license_ciphertext"
    t.string "license_bidx"
    t.index ["line_item_id"], name: "index_user_product_versions_on_line_item_id"
    t.index ["payment_id"], name: "index_user_product_versions_on_payment_id"
    t.index ["product_id"], name: "index_user_product_versions_on_product_id"
    t.index ["product_version_id"], name: "index_user_product_versions_on_product_version_id"
    t.index ["user_id"], name: "index_user_product_versions_on_user_id"
  end

  create_table "user_products", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "product_id", null: false
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.index ["product_id"], name: "index_user_products_on_product_id"
    t.index ["user_id"], name: "index_user_products_on_user_id"
  end

  create_table "users", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.integer "role", default: 0, null: false
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", precision: 6, null: false
    t.datetime "updated_at", precision: 6, null: false
    t.string "slug"
    t.boolean "email_optin", default: false
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "confirmation_sent_at"
    t.string "unconfirmed_email"
    t.integer "payment_method", default: 1
    t.boolean "email_sent", default: false
    t.boolean "sign_in", default: false
    t.boolean "updated_password", default: false
    t.boolean "portal_policy"
    t.datetime "accepted_portal_policy_at"
    t.boolean "existing_user", default: false
    t.boolean "auto_billing", default: true
    t.datetime "curator_token_expire_at"
    t.boolean "curator_product_email", default: true
    t.boolean "portal_product_email", default: true
    t.boolean "curator_marketing_email", default: true
    t.boolean "portal_marketing_email", default: true
    t.text "email_ciphertext"
    t.text "first_name_ciphertext"
    t.text "last_name_ciphertext"
    t.text "full_name_ciphertext"
    t.text "phone_ciphertext"
    t.text "company_name_ciphertext"
    t.text "address_line1_ciphertext"
    t.text "address_line2_ciphertext"
    t.text "city_ciphertext"
    t.text "state_ciphertext"
    t.text "zip_code_ciphertext"
    t.text "country_ciphertext"
    t.text "onelogin_id_ciphertext"
    t.text "username_ciphertext"
    t.text "qb_id_ciphertext"
    t.text "customer_id_ciphertext"
    t.text "other_payment_method_ciphertext"
    t.text "extension_ciphertext"
    t.text "curator_token_ciphertext"
    t.text "membership_site_password_ciphertext"
    t.text "super_admin_ciphertext"
    t.text "imported_ciphertext"
    t.string "email_bidx"
    t.string "first_name_bidx"
    t.string "last_name_bidx"
    t.string "full_name_bidx"
    t.string "phone_bidx"
    t.string "company_name_bidx"
    t.string "address_line1_bidx"
    t.string "address_line2_bidx"
    t.string "city_bidx"
    t.string "state_bidx"
    t.string "zip_code_bidx"
    t.string "country_bidx"
    t.string "onelogin_id_bidx"
    t.string "username_bidx"
    t.string "qb_id_bidx"
    t.string "customer_id_bidx"
    t.string "other_payment_method_bidx"
    t.string "extension_bidx"
    t.string "curator_token_bidx"
    t.string "membership_site_password_bidx"
    t.string "super_admin_bidx"
    t.string "imported_bidx"
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email_bidx"], name: "index_users_on_email_bidx", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["slug"], name: "index_users_on_slug", unique: true
    t.index ["username_bidx"], name: "index_users_on_username_bidx", unique: true
  end

  create_table "versions", options: "ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci ENCRYPTION='y'", force: :cascade do |t|
    t.string "item_type", limit: 191, null: false
    t.bigint "item_id", null: false
    t.string "event", null: false
    t.string "whodunnit"
    t.text "object", size: :long
    t.datetime "created_at"
    t.string "product_version_name", default: ""
    t.string "product_version_number", default: ""
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "billing_infos", "user_cards"
  add_foreign_key "billing_infos", "users"
  add_foreign_key "line_items", "payments"
  add_foreign_key "line_items", "product_versions"
  add_foreign_key "media", "products"
  add_foreign_key "payments", "carts"
  add_foreign_key "payments", "users"
  add_foreign_key "user_cards", "users"
  add_foreign_key "user_product_versions", "line_items"
  add_foreign_key "user_product_versions", "payments"
  add_foreign_key "user_product_versions", "product_versions"
  add_foreign_key "user_product_versions", "products"
  add_foreign_key "user_product_versions", "users"
  add_foreign_key "user_products", "products"
  add_foreign_key "user_products", "users"
end
