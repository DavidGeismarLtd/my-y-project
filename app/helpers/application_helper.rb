module ApplicationHelper
  def default_title
    'Yunoo'
  end

  def title(page_title)
    content_for(:title) { "#{page_title} | #{default_title}" }
  end

  def resource_name
    :user
  end

  def site_config
    @site_config ||= current_tenant.global_config
  end

  def carousel_background_gradient_start
    site_config.background_gradient_start.present? ? site_config.background_gradient_start : '#0575E6'
  end

  def carousel_background_gradient_end
    site_config.background_gradient_end.present? ? "#{site_config.background_gradient_end}CC" : '#021b79CC'
  end

  def resource
    @user ||= User.new
  end

  def devise_mapping
    @devise_mapping ||= Devise.mappings[:user]
  end
end
