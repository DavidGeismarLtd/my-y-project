class FixDatabaseIssues < ActiveRecord::Migration[7.0]
  def change
    add_index :testimonials, [:identifier, :account_id], unique: true
  end
end
