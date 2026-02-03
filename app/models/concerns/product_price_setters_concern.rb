# frozen_string_literal: true

module ProductPriceSettersConcern
  extend ActiveSupport::Concern

  def renewal_price=(value)
    return if value.blank?

    self[:renewal_price] = value.gsub(',', '')
  end

  def sales_price=(value)
    if value.blank?
      self[:sales_price] = nil
      return
    end

    self[:sales_price] = value.gsub(',', '')
  end

  def discount_price=(value)
    if value.blank?
      self[:discount_price] = nil
      return
    end

    self[:discount_price] = value.gsub(',', '')
  end

  def on_boarding_price=(value)
    if value.blank?
      self[:on_boarding_price] = nil
      return
    end

    self[:on_boarding_price] = value.gsub(',', '')
  end

end
