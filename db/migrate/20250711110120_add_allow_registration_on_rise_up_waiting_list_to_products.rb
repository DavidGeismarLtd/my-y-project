class AddAllowRegistrationOnRiseUpWaitingListToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :allow_registration_on_rise_up_waiting_list, :boolean, default: false, null: false
  end
end
