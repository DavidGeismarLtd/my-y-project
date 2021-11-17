class AddFieldsToTicket < ActiveRecord::Migration[6.1]
  def change
    add_column :tickets, :company_name, :string
    add_column :tickets, :learners_count, :string
    add_column :tickets, :themes_of_interest, :text
  end
end
