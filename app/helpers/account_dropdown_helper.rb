module AccountDropdownHelper
  def account_items
    items = []
    if current_user.present? && current_user.customer?
      items << { name: I18n.t('menu.profile'), path: profile_path }
      items << { name: I18n.t('menu.logout'), path: destroy_user_session_path, method: :delete }
    else
      items << { name: I18n.t('menu.login'), path: new_user_session_path }
    end
    items
  end
end
