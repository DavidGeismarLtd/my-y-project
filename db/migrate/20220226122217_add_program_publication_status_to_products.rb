class AddProgramPublicationStatusToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :publication_status, :string, default: 'draft'
  end
end
