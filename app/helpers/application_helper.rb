module ApplicationHelper

  def default_title
    'ZeDental'
  end

  def title(page_title)
    content_for(:title){ "#{page_title} | #{default_title}" }
  end
end
