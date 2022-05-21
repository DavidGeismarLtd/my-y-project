class AddFullToSessions < ActiveRecord::Migration[6.1]
  def change
    add_column :sessions, :full, :boolean, default: true
  end
end
