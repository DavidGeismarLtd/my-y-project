class AddProgramPublicationStatusToProducts < ActiveRecord::Migration[6.1]
  def change
    add_column :products, :publication_status, :string, default: 'draft'
    # for some reason this is not working and must be ran separately
    # binding.pry
    # Program.where(publication_status: 'published').find_each do |program|
    #   product = program.active_product
    #   if product
    #     product.update(publication_status: 'published')
    #   end
    # end
    # binding.pry
  end
end
