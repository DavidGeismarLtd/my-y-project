module AccountDropdownHelper
  def account_items
    items = []
    if current_user.present?
      items << { name: I18n.t('menu.profile'), path: profile_path }
      items << { name: I18n.t('menu.logout'), path: destroy_user_session_path, method: :delete }
    elsif !current_user&.admin?
      items << { name: I18n.t('menu.login'), path: new_user_session_path }
    elsif current_user&.admin?
      items << { name: I18n.t('menu.logout'), path: destroy_administrator_session_path, method: :delete }
    end
    items
  end
end
