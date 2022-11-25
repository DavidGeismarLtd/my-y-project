class RemoveUnusedFieldsPrograms < ActiveRecord::Migration[6.1]
  def change
    remove_column :programs, :only_show_in_available_languages, :boolean
    remove_column :programs, :order, :integer
    remove_column :programs, :publication_status, :string
    remove_column :programs, :session_subscription_mode, :string
    remove_column :programs, :upcoming_date, :date
    remove_column :programs, :description, :text
    remove_column :programs, :best_seller_tag, :boolean
  end
end
