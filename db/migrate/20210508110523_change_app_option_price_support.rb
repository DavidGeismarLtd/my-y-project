class ChangeAppOptionPriceSupport < ActiveRecord::Migration[6.0]
  def change
    change_table :app_options do |t|
      t.monetize :price # Rails 4x and above
    end
    # AppOption.find_each do |app_option|
    #   app_option.price_cents = app_option.price_in_cents
    #   app_option.save!
    # end
    remove_column :app_options, :price_in_cents
  end
end
