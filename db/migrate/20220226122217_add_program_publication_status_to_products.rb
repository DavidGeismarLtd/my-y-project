class AddProgramPublicationStatusToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :publication_status, :string, default: 'draft'
    Program.find_each do |program|
      if program.active_product
        product = program.active_product
        product.publication_status = program.publication_status
        product.save!
      end
    end
  end
end
