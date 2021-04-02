class AddDefaultToDomain < ActiveRecord::Migration[6.0]
  def up
    change_column :accounts, :domain, :string, default: ENV['APP_DOMAIN']
  end

  def down
    change_column :accounts, :domain, :string, default: nil
  end
end
