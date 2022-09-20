class AddFieldsToTickets < ActiveRecord::Migration[6.1]
  def change
    add_column :tickets, :kind, :string
    add_column :tickets, :contact_kind, :string
    add_column :tickets, :contact_level, :string
  end
end
