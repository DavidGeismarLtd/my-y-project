class ChangeDefaultForSessionSubscriptionMode < ActiveRecord::Migration[6.1]
  def up
    change_column_default :programs, :session_subscription_mode, 'unique'
  end

  def down
    change_column_default :programs, :session_subscription_mode, 'sliding'
  end
end
