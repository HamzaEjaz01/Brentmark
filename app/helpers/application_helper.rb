# frozen_string_literal: true

module ApplicationHelper
  include ActionView::Helpers::NumberHelper

  FACEBOOK_URL = 'https://www.facebook.com/brentmark1985'
  LINKED_IN_URL = 'https://www.linkedin.com/company/brentmark-software/about/'
  TWITTER_URL = 'https://twitter.com/brentmark1985'
  INSTAGRAM_URL = 'https://twitter.com/brentmark1985'

  def social_links
    [
      { title: 'Facebook', fa_icon: 'facebook-f', url: FACEBOOK_URL },
      { title: 'LinkedIn', fa_icon: 'linkedin-in', url: LINKED_IN_URL },
      { title: 'Twitter', fa_icon: 'twitter', url: TWITTER_URL },
      { title: 'Instagram', fa_icon: 'instagram', url: INSTAGRAM_URL }
    ]
  end

  def site_title
    content_tag(:title, 'Brentmark Portal')
  end

  def insert_in_array(array, new_element)
    array.unshift(new_element)
  end

  def bootstrap_class_for(flash_type)
    case flash_type.to_sym
    when :alert
      'alert-danger'
    when :notice
      'alert-success'
    when :recaptcha_error
      'alert-danger'
    else
      flash_type.to_s
    end
  end

  def active_sidebar_link?(controller)
    controller_name == controller
  end

  def round_off_price(value)
    return if value.blank?

    number_with_precision(value, precision: 2, delimiter: ',')
  end

  def titleize_string(string)
    return if string.blank?

    string = string.split('_').join(' ')
    string = string.split(' ')

    result = string.map { |word| "#{word[0].upcase}#{word[1..-1]}" }
    result.join(' ')
  end

  def format_date(date)
    return 'N/A' if date.blank?

    date.strftime('%b %d, %Y')
  end

  def est_time_format(datetime)
    return 'N/A' if datetime.blank?

    datetime.strftime('%b %d, %Y, %I:%M%p EST')
  end

  def display_optional_field(value, appent_at_start = nil)
    return 'N/A' if value.blank?
    return value if appent_at_start.blank?

    [appent_at_start, value].join
  end

  def password_hint_text
    'Hint: The password should be at least eight characters long. To make it stronger, use upper and lower case letters, numbers, and symbols like ! " ? $ % ^ & ).'
  end

  def invitation_text(user)
    user.email_sent? ? 'Resend Invitation' : 'Send Invitation'
  end

  def envelop_color?(user)
    user.email_sent? ? 'invitation-color' : ''
  end

  def page_entries_info(collection, entry_name: nil)
    entry_name = if entry_name
                   entry_name.pluralize(collection.size, I18n.locale)
                 else
                   collection.entry_name(count: collection.size).downcase
                 end

    if collection.total_pages < 2
      t('helpers.page_entries_info.one_page.display_entries', entry_name: entry_name,
                                                              count: number_with_precision(collection.total_count, precision: 0, delimiter: ','))
    else
      from = collection.offset_value + 1
      to = collection.offset_value +
           (collection.respond_to?(:records) ? collection.records : collection.to_a).size

      t('helpers.page_entries_info.more_pages.display_entries', entry_name: entry_name,
                                                                first: number_with_precision(from, precision: 0, delimiter: ','),
                                                                last: number_with_precision(to, precision: 0, delimiter: ','),
                                                                total: number_with_precision(collection.total_count, precision: 0, delimiter: ','))
    end.html_safe
  end

  def datetime_db_format(date_string)
    return if date_string.blank?

    date_split = date_string.split(' ')
    date = date_split[0].split('-')
    new_date = [date[2],date[0],date[1]].join('-')

    [new_date, date_split[1], date_split[2]].join(' ')
  end

  def datetimepicker_display_format(datetime)
    return if datetime.blank?

    datetime.strftime('%m-%d-%Y %H:%M%P')
  end

  def date_db_format(date)
    return if date.blank?

    date = date.split('-')
    [date[2],date[0],date[1]].join('-')
  end

  def wordify_boolean(value)
    value ? 'Yes' : 'No'
  end

  def circuit_boolean(value)
    value ? 'On' : 'Off'
  end

  def from_curator?
    session[:from_curator].presence || params[:from_curator]
  end

  def make_bold(string)
    "<b>#{string}</b>".html_safe
  end

  def from_curator?
    session[:from_curator].presence || params[:from_curator]
  end

  def make_bold(string)
    "<b>#{string}</b>".html_safe
  end
end
