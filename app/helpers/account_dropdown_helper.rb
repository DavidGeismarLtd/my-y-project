module AccountDropdownHelper
  def account_items
    items = []
    if current_user.present?
      if current_user.customer? || current_user.organization_manager?
        items << { name: I18n.t('menu.profile'), path: profile_path,
                   method: :get }
      end
      items << { name: I18n.t('menu.logout'), path: destroy_user_session_path, method: :delete }
    elsif current_tenant.enable_sign_ups
      items << { name: I18n.t('menu.login'), path: new_user_session_path }
      items << { name: I18n.t('menu.sign_up'), path: sign_up_path }
    end
    items
  end
end
