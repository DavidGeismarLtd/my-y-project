class AddRankingPercentageToProduct < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :ranking_percentage, :integer
  end
end
