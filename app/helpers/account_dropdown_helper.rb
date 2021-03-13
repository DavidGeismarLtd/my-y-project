module AccountDropdownHelper
  def account_items
    items = []
    if current_user.present?
      items << { name: 'Mon profil', path: profile_path }
      items << { name: 'Se déconnecter', path: destroy_user_session_path, method: :delete }
    elsif !current_administrator
      items << { name: 'Se connecter', path: new_user_session_path }
    end
    items
  end
end
