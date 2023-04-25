class ChangePlanPriceSupport < ActiveRecord::Migration[6.0]
  def change
    change_table :plans do |t|
      t.monetize :price # Rails 4x and above
    end
    # Plan.find_each do |plan|
    #   plan.price_cents = plan.price_in_cents
    #   plan.save!
    # end
    remove_column :plans, :price_in_cents
  end
end
