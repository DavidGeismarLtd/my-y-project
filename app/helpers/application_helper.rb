module ApplicationHelper
  def default_title
    'starter_plan'
  end

  def title(page_title)
    content_for(:title) { "#{page_title} | #{default_title}" }
  end

  def resource_name
    :user
  end

  def resource
    @user ||= User.new
  end

  def devise_mapping
    @devise_mapping ||= Devise.mappings[:user]
  end
end
