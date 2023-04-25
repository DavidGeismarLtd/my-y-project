class AddDurationsToRiseUpModules < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_modules, :duration_in_hours, :integer, default: 0
    add_column :rise_up_modules, :duration_in_minutes, :integer, default: 0
  end
end
