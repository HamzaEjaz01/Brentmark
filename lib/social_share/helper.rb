# frozen_string_literal: true

module SocialShare
  module Helper
    FACEBOOK_BASE_LINK = 'https://www.facebook.com/sharer.php'
    TWITTER_BASE_LINK = 'https://twitter.com/share'
    PINTEREST_BASE_LINK = 'http://pinterest.com/pin/create/button'

    def facebook_link(url, opts: {}, styles: {})
      build_social_share_item(
        section_class: styles[:section_class],
        social_share_url: facebook_url(opts[:base_link], url),
        section_tag: opts[:section_tag].presence || :li
      ) do
        span_tags(
          opts[:text].presence || t('social_share.facebook_share_text'),
          styles[:icon_classes]
        )
      end
    end

    def twitter_link(url, opts: {}, styles: {})
      build_social_share_item(
        section_class: styles[:section_class],
        social_share_url: twitter_url(opts[:base_link], url, opts[:share_text]),
        section_tag: opts[:section_tag].presence || :li
      ) do
        span_tags(
          opts[:text].presence || t('social_share.twitter_share_text'),
          styles[:icon_classes]
        )
      end
    end

    def pinterest_link(url, media, opts: {}, styles: {})
      build_social_share_item(
        section_class: styles[:section_class],
        social_share_url: url,
        section_tag: opts[:section_tag].presence || :li
      ) do
        span_tags(
          opts[:text].presence || t('social_share.pinterest_share_text'),
          styles[:icon_classes]
        )
      end
    end

    def email_link(subject, body, opts: {}, styles: {})
      build_social_share_item(
        section_class: "#{styles[:section_class]} mail",
        social_share_url: mailto_url(subject, body),
        section_tag: opts[:section_tag].presence || :li
      ) do
        span_tags(
          opts[:text].presence || t('social_share.email_share_text'),
          styles[:icon_classes]
        )
      end
    end

    private

    def build_social_share_item(section_tag:, section_class:, social_share_url:)
      content_tag(
        section_tag,
        link_to(social_share_url, target: '_blank', rel: 'noopener') do
          yield
        end,
        class: section_class
      )
    end

    def span_tags(share_text, icon_classes)
      concat(content_tag(:span, content_tag(:i, '', class: icon_classes), class: 'icon'))
      concat(content_tag(:span, share_text, class: 'text'))
    end

    def facebook_url(base_link, url)
      link = "#{base_link || FACEBOOK_BASE_LINK}?u=#{url}"

      link
    end

    def twitter_url(base_link, url, share_text)
      link = "#{base_link || TWITTER_BASE_LINK}?url=#{url}"
      return link if share_text.blank?

      link += "&text=#{share_text}"
      link
    end

    def pinterest_url(media, url, base_link, description)
      link = "#{base_link || PINTEREST_BASE_LINK}?media=#{media}&url=#{url}"
      return link if description.blank?

      link += "&description=#{description}"
      link
    end

    def mailto_url(subject, body)
      "mailto:?subject=#{subject}&body=#{body}"
    end
  end
end

ActiveSupport.on_load(:action_view) do
  include SocialShare::Helper
end
