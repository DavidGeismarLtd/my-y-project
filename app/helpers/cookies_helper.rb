module CookiesHelper
  def functionnal_cookies_accepted?
    cookie_preferences.include?('functional') || cookie_preferences.include?('all')
  end

  def performance_cookies_accepted?
    cookie_preferences.include?('performance') || cookie_preferences.include?('all')
  end

  def cookie_preferences
    cookies[:'_zedental-cookie-preferences']&.split(',') || []
  end
end
