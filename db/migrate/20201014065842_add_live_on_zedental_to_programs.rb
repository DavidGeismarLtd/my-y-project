class AddLiveOnZedentalToPrograms < ActiveRecord::Migration[6.0]
  def change
    add_column :programs, :live_on_zedental, :boolean, default: false
  end
end
