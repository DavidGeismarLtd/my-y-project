module AccountDropdownHelper
  def account_items
    items = []
    if current_user.present?
      if current_user.customer? || current_user.organization_manager?
        items << { name: I18n.t('menu.profile'), path: main_app.profile_path, icon: 'fa-fw fa-solid fa-user',
                   method: :get }
      end
      if current_user&.admin?
        items << { name: I18n.t('menu.admin_space'), path: admin_root_path, icon: 'fa-fw fa-solid fa-user-gear' }
      end
      if current_user&.organization_manager?
        items << { name: I18n.t('menu.organization_space'), path: main_app.organization_path(current_user.organization), icon: 'fa-fw fa-solid fa-building' }
      end
      if current_user&.customer? && current_user&.registrations.present?
        items << { name: I18n.t('menu.pedagogical_space'), path: pedagogical_space_path, icon: 'fa-fw fa-solid fa-graduation-cap' }
      end
      items << { name: I18n.t('menu.logout'), path: main_app.destroy_user_session_path, method: :delete, icon: 'fa-fw fa fa-sign-out', separator: true, data: { turbo: false } }
    elsif @catalog.signup_enabled?
      items << { name: I18n.t('menu.login'), path: main_app.new_user_session_path }
      items << { name: I18n.t('menu.sign_up'), path: sign_up_path }
    end
    items
  end
end
