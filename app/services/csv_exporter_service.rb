# frozen_string_literal: true

class CsvExporterService
  attr_reader :model, :actual_fields, :record_ids, :associated_models, :display_header

  include ApplicationHelper

  def initialize(model_name, record_ids = nil)
    @model = model_name
    @actual_fields = model.csv_export_fields
    @display_header = model.csv_display_header
    @record_ids = record_ids
    @associated_models = model.associated_models
  end

  def call
    model_data = model
    model_data = model.where(id: record_ids) if record_ids.present?

    model_data = model_data.latest.includes(associated_models)
    download_history_values = download_history(model_data)
    payment_type_data = payment_type(model_data)

    model_data = extract_attributes(model_data, actual_fields)

    update_rows_data(actual_fields, model_data, download_history_values, payment_type_data)
    generate_csv(model_data)
  end

  private

  def generate_csv(model_data)
    csv_data = CsvData.new(display_header, model_data)
    CsvGenerator.new(csv_data).csv
  end

  def update_rows_data(header, header_values, version_history, payment_type_data)
    status_header_index = display_header.index('Active/Inactive')
    title_header_index = display_header.index('Title') || display_header.index('Product Name')
    download_dates_index = display_header.index('Download Dates')
    payment_type_index = display_header.index('Payment Type')
    price_index = display_header.index('Original Price($)')
    portal_policy_index = display_header.index('Accepted Portal Policy At')
    portal_marketing_email_index = display_header.index('Brentmark Marketing Emails')
    portal_product_email_index = display_header.index('Brentmark Product Emails')
    curator_marketing_email_index = display_header.index('Curator Marketing Emails')
    curator_product_email_index = display_header.index('Curator Product Emails')

    header_values.each_with_index do |record, index|
      map_enums_to_strings(header, record)
      download_dates_index && record.insert(download_dates_index, version_history[index])
      map_active_inactive(status_header_index, record)
      remove_special_characters(title_header_index, record)
      add_payment_type(payment_type_index, record, payment_type_data, index)
      format_price(price_index, record)
      format_portal_policy_datetime(portal_policy_index, record)
      map_override_email_preferences(portal_marketing_email_index, record)
      map_override_email_preferences(portal_product_email_index, record)
      map_override_email_preferences(curator_marketing_email_index, record)
      map_override_email_preferences(curator_product_email_index, record)
    end
  end

  def map_enums_to_strings(header, record)
    associated_models.each do |associated_model|
      model_name = associated_model == :media ? Media : associated_model.to_s.classify.constantize
      enums_hash = model_name.defined_enums

      exported_enums_hash = enums_hash.select do |key, _value|
        next if model.to_s == 'UserProductVersion' && key == 'status'
        key.in?(header)
      end
      enum_header_indexes = exported_enums_hash.keys.collect { |key| header.index(key) }

      enum_header_indexes.each_with_index do |value, e_index|
        record[value] = titleize_string(exported_enums_hash.values[e_index].map { |k, v| k if v == record[value] }.compact.first)
      end
    end
  end

  def download_history(model_data)
    return nil unless model.name == 'UserProductVersion'

    version_history = []
    model_data.each do |subscription|
      if subscription.product.web_app?
        version_history << ''
      else
        subscription_downloads(subscription, version_history)
      end
    end

    version_history
  end

  def payment_type(model_data)
    return nil unless model.name == 'UserProductVersion'

    model_data.collect(&:automated?)
  end

  def subscription_downloads(subscription, version_history)
    grouped_versions = subscription.versions.group_by(&:product_version_name)

    result = grouped_versions.collect do |_, collection|
      version = collection.first

      "#{version.product_version_name} - #{version.product_version_number} - #{est_time_format(version.created_at)}"
    end
    version_history << result
  end

  def map_active_inactive(index, record)
    return if index.blank?

    record[index] = record[index] == true ? 'Active' : 'Inactive'
  end

  def remove_special_characters(index, record)
    return if index.blank?

    record[index] = record[index]&.gsub('™', '')
    record[index] = record[index]&.gsub('’', ',')
  end

  def add_payment_type(payment_index, record, payment_type_data, index)
    return if payment_index.blank?

    payment_type = payment_type_data[index] == true ? 'Automated' : 'Manual'
    record.insert(payment_index, payment_type)
  end

  def format_price(price_index, record)
    return if price_index.blank?

    record[price_index] = round_off_price(record[price_index])
    record[price_index] = record[price_index].to_s.split('.00')[0]
  end

  def format_portal_policy_datetime(portal_policy_index, record)
    return if portal_policy_index.blank?

    record[portal_policy_index] = est_time_format(record[portal_policy_index])
  end

  def map_override_email_preferences(index, record)
    return if index.blank?

    record[index] = record[index] == 0 ? 'OFF' : 'ON'
  end

  def extract_attributes(data, attributes)
    model_data = []
    data.each do |record|
      model_data << attributes.map { |attr| extract_value(record, attr) }
    end

    model_data
  end

  def extract_value(record, attr)
    attr_path = attr.split('.')

    attr_path.reduce(record) do |obj, method|
      next nil if obj.nil?

      if obj.respond_to?(method)
        value = obj.public_send(method)

        if value.is_a?(ActiveRecord::Relation) || (value.is_a?(Array) && value.first.is_a?(ActiveRecord::Base))
          next_method = attr_path[attr_path.index(method) + 1]
          if next_method
            return value.map { |item| item.public_send(next_method) if item.respond_to?(next_method) }.compact.join(', ')
          else
            return value
          end
        else
          value
        end
      else
        nil
      end
    end
  end
end
