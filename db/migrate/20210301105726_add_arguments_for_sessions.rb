class AddArgumentsForSessions < ActiveRecord::Migration[6.0]
  def change
    add_column :products, :free, :boolean, default: false
    create_join_table :arguments, :sessions do |t|
      t.index [:argument_id, :session_id]
    end
  end
end
