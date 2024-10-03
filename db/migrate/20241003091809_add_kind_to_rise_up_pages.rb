class AddKindToRiseUpPages < ActiveRecord::Migration[7.0]
  def change
    add_column :rise_up_pages, :kind, :string, default: 'standalone', null: false
  end
end
