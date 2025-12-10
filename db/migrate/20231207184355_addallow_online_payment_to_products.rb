class AddallowOnlinePaymentToProducts < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :allow_online_payment, :boolean, default: false
  end
end
