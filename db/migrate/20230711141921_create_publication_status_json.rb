class CreatePublicationStatusJson < ActiveRecord::Migration[7.0]
  def change
    add_column :products, :publication_status, :jsonb
  end
end
