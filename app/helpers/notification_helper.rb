# frozen_string_literal: true

require 'action_view'

module NotificationHelper
  include ActionView::Helpers::DateHelper

  def wordify_sent_notification(sent)
    sent ? 'Publish' : 'Unpublish'
  end

  def publication_time(notification)
    return est_time_format(notification.created_at) if notification.publish_at.blank?

    est_time_format(notification.publish_at)
  end

  def notifications_products(notification)
    notification.products.map(&:title).split(',').join(', ')
  end

  def notification_publish_in_words(notification)
    publish_time = notification.created_at
    hours_diff = ((Time.zone.now - publish_time.to_time) / 1.hour).to_i

    if hours_diff <= 24
      [distance_of_time_in_words(Time.zone.now, publish_time), ' ago'].join
    else
      publish_time.to_date.strftime('%b %d, %Y')
    end
  end

  def replace_iframe_img_hyperlink(html_text)
    parsed_html = Nokogiri::HTML(html_text)

    parsed_html.xpath('//iframe').each do |node|
      node.name = 'a'
      node.set_attribute('href', node.get_attribute('src'))
      poster_image_url = node.get_attribute('data-poster')

      poster_image_url = poster_image_url.presence || [Rails.application.credentials[Rails.env.to_sym][:domain],
                                                       'images/video-img.png'].join('/')

      node.children = "<img src=#{poster_image_url} width='100' height='100'
                                    alt='click to watch the video'></img>"
    end

    parsed_html.to_html
  end

  def signature_dropdown(notification, curator_signatures, portal_signatures)
    return portal_signatures.collect { |signature| [signature.title,signature.id] } if notification&.signature&.brentmark?
    return curator_signatures.collect { |signature| [signature.title,signature.id] }
  end
end
