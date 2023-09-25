class AddLifecycleToSkills < ActiveRecord::Migration[7.0]
  def change
    add_column :skills, :lifecycle, :string, default: 'live'
  end
end
