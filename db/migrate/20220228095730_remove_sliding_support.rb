class RemoveSlidingSupport < ActiveRecord::Migration[6.1]
  def change
    # Program.where(session_subscription_mode: 'sliding')
    #        .update_all(session_subscription_mode: 'unique')
  end
end
