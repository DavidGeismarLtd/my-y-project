class AddSessionIdToFormResults < ActiveRecord::Migration[7.0]
  def change
    add_column :form_results, :session_id, :string
    add_column :form_results, :current_step, :string
    add_index :form_results, :session_id
  end
end
