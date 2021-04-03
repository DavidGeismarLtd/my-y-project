class AddUniqueIndexDomainSubdomain < ActiveRecord::Migration[6.0]
  def change
    add_index :accounts, [:subdomain, :domain], unique: true
  end
end
