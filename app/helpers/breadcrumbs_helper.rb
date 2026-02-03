# frozen_string_literal: true

module BreadcrumbsHelper
  def breadcrumbs(*breadcrumbs)
    return fetch_breadcrumb_markup if breadcrumbs.blank?

    breadcrumbs_content = []

    breadcrumbs.each do |breadcrumb|
      breadcrumbs_content << content_tag(:li, sanitize(breadcrumb))
    end

    content_for :breadcrumbs, safe_join(breadcrumbs_content)
  end

  def fetch_breadcrumb_markup
    breadcrumbs = content_for :breadcrumbs

    content_tag(:div, content_tag(:ul, breadcrumbs), class: 'breadcrumbs')
  end

  def page_heading(heading = nil)
    return fetch_page_heading_markup if heading.blank?

    content_for :page_heading do
      content_tag(:span, heading)
    end
  end

  def fetch_page_heading_markup
    page_heading = content_for :page_heading

    content_tag(:div, page_heading, class: 'title')
  end
end
