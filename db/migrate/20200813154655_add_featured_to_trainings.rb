class AddFeaturedToTrainings < ActiveRecord::Migration[6.0]
  def change
    add_column :trainings, :featured, :boolean
  end
end
