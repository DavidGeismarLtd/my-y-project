class ChangeDefaultRegistrationMode < ActiveRecord::Migration[6.0]
  def change
    change_column_default(:programs, :session_subscription_mode, 'sliding')
  end
end
