class AddDomainToAccount < ActiveRecord::Migration[6.0]
  def change
    add_column :accounts, :domain, :string
  end
end
